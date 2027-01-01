#Requires AutoHotkey v2.0
#SingleInstance Force
; ============================================================
;  LuemPlian (ลืมเปลี่ยน) v1.5 - แก้ข้อความที่พิมพ์ผิดภาษา ไทย (เกษมณี) <-> อังกฤษ (US)
;  วิธีใช้: คลุมข้อความ แล้วกด Alt+Q
;  สร้างโดย Wiputpong K. ร่วมกับ Claude | https://github.com/wiputpong-k
; ============================================================

; ---------------- ตั้งค่า (แก้ได้) ----------------
; ^ = Ctrl, ! = Alt, + = Shift, # = Win
; SC010 คือตำแหน่งปุ่ม Q บนคีย์บอร์ด (ใช้ตำแหน่ง เพื่อให้กดได้ทั้งตอนเป็นไทยและอังกฤษ)
; ปุ่มอื่น: A = SC01E, S = SC01F, D = SC020, W = SC011
FIX_KEY := "!SC010"
KEY_NAME := "Alt+Q"

; สลับคีย์บอร์ดให้ตรงกับภาษาที่แก้แล้ว
SWITCH_KEYBOARD := true

; เวลารอก่อนคืน clipboard เดิม (ms) ถ้าได้ข้อความเก่ามาแทน ให้เพิ่มค่านี้
PASTE_WAIT := 300

; ไม่ทำงานในโปรแกรมเหล่านี้ เพราะ Ctrl+C คือคำสั่งหยุดโปรแกรม
TERMINALS := ["WindowsTerminal.exe", "cmd.exe", "powershell.exe", "pwsh.exe"
    , "conhost.exe", "OpenConsole.exe", "mintty.exe", "putty.exe"]

; โปรแกรมที่ copy ทั้งบรรทัดเองเมื่อไม่ได้คลุมข้อความ
LINE_COPY_APPS := ["Code.exe", "Cursor.exe", "devenv.exe", "Arduino IDE.exe"]

; คำทับศัพท์ที่มักพิมพ์ครึ่งไทยครึ่งอังกฤษ (ซ้าย = ที่พิมพ์, ขวา = ที่ต้องการ) เพิ่มเองได้
; ถ้าอยากได้ภาษาอังกฤษ ให้เปลี่ยนด้านขวา เช่น "อัพload", "upload"
MIXED_WORDS := Map(
    "อัพload", "อัพโหลด",
    "อัปload", "อัปโหลด",
    "ดาวน์load", "ดาวน์โหลด",
    "อัพdate", "อัพเดต",
    "อัปdate", "อัปเดต",
    "อัพgrade", "อัพเกรด",
    "อัปgrade", "อัปเกรด"
)

; ---------------- ตารางแป้น ----------------
; ตัวอักษรตำแหน่งเดียวกันของสองบรรทัด คือปุ่มเดียวกันบนคีย์บอร์ด
KEYS_EN := "``1234567890-=qwertyuiop[]\asdfghjkl`;'zxcvbnm,./"
    . "~!@#$%^&*()_+QWERTYUIOP{}|ASDFGHJKL:`"ZXCVBNM<>?"
KEYS_TH := "_ๅ/-ภถุึคตจขชๆไำพะัีรนยบลฃฟหกดเ้่าสวงผปแอิืทมใฝ"
    . "%+๑๒๓๔ู฿๕๖๗๘๙๐`"ฎฑธํ๊ณฯญฐ,ฅฤฆฏโฌ็๋ษศซ.()ฉฮฺ์?ฒฬฦ"

; เครื่องหมายที่ใช้ครอบข้อความ
WRAPPERS := "[]{}<>`"'"

; รูปแบบที่เป็นไปไม่ได้ในการสะกดภาษาไทย เช่น ขึ้นต้นด้วยสระบน หรือวรรณยุกต์ซ้อนกัน
BAD_THAI := "^[ะ-ฺ็-๎ๅ]"
    . "|[ิ-ฺั][ะ-ฺ]"
    . "|[เ-ไ](?![ก-ฮ])"
    . "|[่-๋][ิ-ฺั็-๋]"
    . "|า[าำิ-ฺั็-์]"
    . "|[ะำ][ะาำิ-ฺั็-์]"
    . "|[ก-ฮ]์[ะ-ฺ]"

; ---------------- เริ่มทำงาน ----------------
EnToTh := Map(), ThToEn := Map()
Loop StrLen(KEYS_EN) {
    e := SubStr(KEYS_EN, A_Index, 1), t := SubStr(KEYS_TH, A_Index, 1)
    EnToTh[e] := t
    if !ThToEn.Has(t)
        ThToEn[t] := e
}

TECH_FILE := A_ScriptDir "\tech_words.txt"
STARTUP_LINK := A_Startup "\LuemPlian.lnk"
TechTime := ""
ThWords := LoadWords(A_ScriptDir "\th_words.txt")
EnWords := LoadWords(A_ScriptDir "\en_words.txt")
TechWords := Map()
ReloadTechIfChanged()

; โหมดทดสอบ: LuemPlian.ahk --test input.txt output.txt
if (A_Args.Length = 3 && A_Args[1] = "--test") {
    out := FileOpen(A_Args[3], "w", "UTF-8-RAW")
    Loop Parse FileRead(A_Args[2], "UTF-8"), "`n", "`r"
        out.Write(FixText(A_LoopField).text "`n")
    out.Close()
    ExitApp()
}

Busy := false
Hotkey(FIX_KEY, FixSelection)
BuildTrayMenu()
Notify("LuemPlian พร้อมใช้งาน: คลุมข้อความแล้วกด " KEY_NAME, 2500)

; ============================================================
;  ส่วนที่ 1: คลุมข้อความ -> แก้ -> วางทับ
; ============================================================
FixSelection(*) {
    global Busy
    if Busy
        return
    Busy := true
    try
        DoFixSelection()
    catch as err
        Notify("LuemPlian ผิดพลาด: " err.Message)
    finally
        Busy := false
}

DoFixSelection() {
    app := ""
    try app := WinGetProcessName("A")
    if InList(app, TERMINALS) {
        Notify("LuemPlian ไม่ทำงานใน terminal")
        return
    }
    ReloadTechIfChanged()

    ; กันไม่ให้การปล่อย Alt ไปเปิดแถบเมนูของโปรแกรม
    Send("{Blind}{vkE8}")
    ; รอให้ปล่อยปุ่มก่อน ไม่อย่างนั้น Ctrl+C จะกลายเป็น Ctrl+Alt+C
    if !(KeyWait("Ctrl", "T2") && KeyWait("Alt", "T2") && KeyWait("Shift", "T2")) {
        Notify("ปล่อยปุ่ม " KEY_NAME " แล้วลองใหม่")
        return
    }

    saved := ClipboardAll()
    try {
        A_Clipboard := ""
        Send("^{vk43sc02E}")            ; Ctrl+C ตามตำแหน่งปุ่ม ใช้ได้ทุกภาษา
        if !ClipWait(1) {
            Notify("คลุมข้อความก่อน แล้วกด " KEY_NAME)
            return
        }
        original := A_Clipboard
        if InList(app, LINE_COPY_APPS) && RegExMatch(original, "^[^\r\n]*\r?\n$") {
            Notify("คลุมข้อความก่อน แล้วกด " KEY_NAME)
            return
        }
        result := FixText(original)
        if (result.count = 0) {
            Notify("ไม่พบคำที่ต้องแก้")
            return
        }
        A_Clipboard := result.text
        Send("^{vk56sc02F}")            ; Ctrl+V
        Sleep(PASTE_WAIT)
        if SWITCH_KEYBOARD
            SwitchKeyboard(result.lang)
        Notify("แก้แล้ว " result.count " จุด")
    } finally {
        A_Clipboard := saved            ; คืน clipboard เดิมเสมอ
    }
}

; สั่ง Windows เปลี่ยนภาษาของหน้าต่างที่ใช้อยู่ (ไม่ได้จำลองการกด Alt+Shift)
SwitchKeyboard(lang) {
    want := (lang = "th") ? 0x1E : 0x09
    count := DllCall("GetKeyboardLayoutList", "Int", 0, "Ptr", 0)
    if (count < 1)
        return
    list := Buffer(count * A_PtrSize, 0)
    DllCall("GetKeyboardLayoutList", "Int", count, "Ptr", list)
    Loop count {
        hkl := NumGet(list, (A_Index - 1) * A_PtrSize, "Ptr")
        if ((hkl & 0x3FF) = want) {
            hwnd := WinExist("A")
            try hwnd := ControlGetFocus("A") || hwnd
            try PostMessage(0x50, 0, hkl, , "ahk_id " hwnd)   ; WM_INPUTLANGCHANGEREQUEST
            return
        }
    }
}

; ============================================================
;  ส่วนที่ 2: ตัดสินว่าคำไหนต้องแปลง
; ============================================================
; แยกข้อความตามช่องว่าง แล้วตรวจทีละคำ (ช่องว่างและการขึ้นบรรทัดคงเดิม)
FixText(text) {
    items := [], pos := 1
    while RegExMatch(text, "\s+|\S+", &m, pos) {
        pos := m.Pos + m.Len
        if RegExMatch(m[0], "^\s") {
            items.Push({old: m[0], new: m[0], kind: InStr(m[0], "`n") ? "newline" : "space"})
            continue
        }
        for part in SplitScripts(m[0]) {
            if IsLone(part, SubStr(text, 1, m.Pos - 1)) {
                items.Push({old: part, new: part, kind: "lone"})
                continue
            }
            fixed := FixToken(part)
            if (fixed !== part)
                kind := EndsInThai(fixed) ? "to-th" : "to-en"
            else
                kind := "keep"
            items.Push({old: part, new: fixed, kind: kind})
        }
    }
    FixLoneSymbols(items)

    out := "", count := 0, lang := ""
    for item in items {
        out .= item.new
        if (item.new !== item.old) {
            count++
            lang := EndsInThai(item.new) ? "th" : "en"
        }
    }
    return {text: out, count: count, lang: lang}
}

; ตัวเดี่ยว เช่น "๙" หรือ "ๆ" บอกความหมายเองไม่ได้ ต้องดูคำข้างหน้า
; เช่น "ฟสะ ๙ ๆ" คำแรกถูกแก้เป็น alt จึงแก้ต่อเป็น "alt + q" แต่ "มาก ๆ" คงเดิม
FixLoneSymbols(items) {
    prev := ""
    for item in items {
        if (item.kind = "space")
            continue
        if (item.kind = "newline") {
            prev := ""
            continue
        }
        if (item.kind = "lone") {
            core := Trim(item.old, WRAPPERS)
            if (prev = "to-en" && HasThai(core))
                item.new := StrReplace(item.old, core, Convert(core, ThToEn)), item.kind := "to-en"
            else if (prev = "to-th" && core == "q")
                item.new := StrReplace(item.old, core, "ๆ"), item.kind := "to-th"
        }
        prev := item.kind
    }
}

IsLone(token, before) {
    if (StrLen(token) = 1)
        return true
    if HasThai(token)
        return StrLen(Trim(token, WRAPPERS)) = 1
    if RegExMatch(token, "^[\[({].[\])}]$")
        return true
    ; "z]" คือตัว z ปิดวงเล็บ ถ้ามี [ เปิดค้างอยู่ ถ้าไม่มีคือคำว่า "ผล"
    return RegExMatch(token, "^.\]$") && RegExMatch(before, "(^|\s)\[[^\]]*$")
}

; คำไทยติดกับคำอังกฤษ เช่น "ใช้firmwareใหม่" ให้แยกตรวจทีละส่วน
SplitScripts(token) {
    if !(HasThai(token) && RegExMatch(token, "[A-Za-z]"))
        return [token]
    parts := [], pos := 1
    while RegExMatch(token, "[ก-๛]+|[^ก-๛]+", &m, pos) {
        parts.Push(m[0])
        pos := m.Pos + m.Len
    }
    return parts
}

FixToken(token) {
    if RegExMatch(token, "i)^(https?://|www\.)|^\S+@\S+\.\S+$")
        return token
    return HasThai(token) ? FixFromThai(token) : FixFromEnglish(token)
}

; ตอนนี้เป็นตัวอังกฤษ: ควรเป็นไทยไหม
FixFromEnglish(token) {
    if IsTech(token)
        return token
    ; [ และ ] เป็นได้ทั้งวงเล็บและตัว บ/ล จึงลองทั้งสองแบบ แล้วเลือกแบบที่เป็นคำไทยมากกว่า
    best := token, bestScore := 0
    for typed in UndoAutoCorrect(token) {
        for v in BracketVariants(typed) {
            if (v.core = "")
                continue
            r := ThaiCandidate(v.core)
            if (r.score = 0)
                continue
            rank := ThaiScore(r.text, 0.05)     ; ถ้าใกล้เคียงกัน เลือกแบบที่เป็นคำยาว ๆ น้อยคำ
            if (rank > bestScore)
                best := v.head r.text v.tail, bestScore := rank
        }
    }
    return best
}

; Word และบางโปรแกรมแก้ตัวอักษรให้เองระหว่างพิมพ์ เช่น g= เป็น G= และ ' เป็น ’
; จึงต้องลองย้อนกลับเป็นปุ่มที่กดจริงก่อนแปลง
UndoAutoCorrect(token) {
    plain := token
    for smart, key in Map("’", "'", "‘", "'", "“", '"', "”", '"', "…", "...", "–", "-")
        plain := StrReplace(plain, smart, key)
    list := [plain]
    if RegExMatch(plain, "^([^A-Za-z]*)([A-Z])(.*)$", &m)
        list.Push(m[1] StrLower(m[2]) m[3])
    return list
}

BracketVariants(token) {
    list := [{head: "", core: token, tail: ""}]
    head := RegExMatch(token, "^[\[({`"]+", &m) ? m[0] : ""
    tail := RegExMatch(token, "[\])}`"]+$", &m) ? m[0] : ""
    n := StrLen(token)
    if (head != "")
        list.Push({head: head, core: SubStr(token, StrLen(head) + 1), tail: ""})
    if (tail != "")
        list.Push({head: "", core: SubStr(token, 1, n - StrLen(tail)), tail: tail})
    if (head != "" && tail != "" && n > StrLen(head tail))
        list.Push({head: head, core: SubStr(token, StrLen(head) + 1, n - StrLen(head tail)), tail: tail})
    return list
}

; คืนคำไทยพร้อมคะแนน ถ้าไม่ควรแปลง คะแนนเป็น 0
ThaiCandidate(token) {
    no := {text: token, score: 0}
    asIs := EnglishScore(token)
    if (asIs >= 0.8 || IsTech(token) || StrLen(token) < 2)
        return no
    thai := Convert(token, EnToTh)
    need := 0.7
    if RegExMatch(thai, BAD_THAI) {
        ; สะกดเป็นไทยไม่ได้ ยกเว้นประโยคยาวที่อาจมีพิมพ์ตกแค่จุดเดียว
        if (StrLen(token) < 8 || RegExMatch(token, "^[A-Za-z.]+$"))
            return no
        need := 0.6
    }
    score := ThaiScore(thai)
    return (score >= need && score > asIs + 0.2) ? {text: thai, score: score} : no
}

; ตอนนี้เป็นตัวไทย: ควรเป็นอังกฤษไหม
FixFromThai(token) {
    core := Trim(token, WRAPPERS)        ; วงเล็บไม่มีบนแป้นไทย จึงเป็นวงเล็บจริงเสมอ
    if (StrLen(core) < 2)
        return token
    eng := Convert(core, ThToEn)
    asIs := ThaiScore(core)
    ; คำอังกฤษจริงที่บังเอิญตัดเป็นคำไทยสั้น ๆ ได้ เช่น "ไนพา" = work
    if (EnWords.Has(StrLower(eng)) && !ThWords.Has(core) && (asIs < 1 || StrLen(eng) >= 4))
        return StrReplace(token, core, eng)
    if (asIs < 1) {
        if IsTech(eng) || EnglishScore(eng) = 1 || IsCombo(eng)
            return StrReplace(token, core, eng)
        if (asIs = 0 && RegExMatch(eng, "^[A-Z][A-Z0-9]+$") && RegExMatch(eng, "[A-Z].*[A-Z]"))   ; ตัวย่อ
            return StrReplace(token, core, eng)
    }
    mixed := FixEnglishTail(core)
    if (mixed !== core)
        return StrReplace(token, core, mixed)
    if (asIs < 0.6 && RegExMatch(core, BAD_THAI) && RegExMatch(eng, "^[A-Za-z.]{5,}$"))
        return StrReplace(token, core, eng)
    ; "ข" ท้ายคำอาจเป็น "-" เช่น "ำอำืะข" = event- จึงตรวจเฉพาะส่วนหน้า
    if (asIs < 1 && RegExMatch(core, "^(.{2,}?)(ข+)$", &m)) {
        head := FixFromThai(m[1])
        if (head !== m[1] && RegExMatch(head, "[A-Za-z]+$", &w) && (EnWords.Get(StrLower(w[0]), 99999) <= 25000 || IsTech(w[0])))
            return StrReplace(token, core, head Convert(m[2], ThToEn))
    }
    return token
}

; คำไทยที่ถูกแล้ว ตามด้วยคำอังกฤษที่พิมพ์ผิดแป้น เช่น "อัพสนฟก" = อัพ + load
FixEnglishTail(core) {
    if ThWords.Has(core)
        return core
    Loop StrLen(core) - 5 {
        head := SubStr(core, 1, A_Index + 1), tail := SubStr(core, A_Index + 2)
        eng := Convert(tail, ThToEn)
        if (EnWords.Get(eng, 99999) <= 25000 && !ThWords.Has(tail) && ThaiScore(head) = 1)
            return MIXED_WORDS.Get(head eng, head eng)
    }
    return core
}

; คำที่ต่อด้วยเครื่องหมาย เช่น alt+q, ctrl+shift+a, input/output
IsCombo(text) {
    if !RegExMatch(text, "^[A-Za-z]{2,}([+/&][A-Za-z0-9]+)+$")
        return false
    for part in StrSplit(text, ["+", "/", "&"])
        if !(StrLen(part) = 1 || EnWords.Has(StrLower(part)) || IsTech(part) || RegExMatch(part, "i)^F\d+$"))
            return false
    return true
}

; สัดส่วนตัวอักษรที่อยู่ในคำไทยจริง (ตัดคำจากพจนานุกรม) 0 ถึง 1
ThaiScore(text, wordCost := 0) {
    n := StrLen(text)
    if (n = 0)
        return 0
    best := [0]                          ; best[i+1] = จำนวนตัวอักษรที่ตรงใน i ตัวแรก
    Loop n {
        i := A_Index, top := best[i]
        Loop Min(i, 20) {
            if ThWords.Has(SubStr(text, i - A_Index + 1, A_Index))
                top := Max(top, best[i - A_Index + 1] + A_Index - wordCost)
        }
        best.Push(top)
    }
    return best[n + 1] / n
}

; สัดส่วนตัวอักษรที่อยู่ในคำอังกฤษจริง 0 ถึง 1
EnglishScore(text) {
    total := StrLen(Trim(text, ".,?!()"))
    if (total = 0)
        return 0
    hit := 0, pos := 1
    while RegExMatch(text, "[A-Za-z]+", &m, pos) {
        if EnWords.Has(StrLower(m[0]))
            hit += m.Len
        pos := m.Pos + m.Len
    }
    return hit / total
}

IsTech(text) => TechWords.Has(StrLower(text)) || TechWords.Has(StrLower(Trim(text, ".,?!()[]:;`"'")))

HasThai(text) => RegExMatch(text, "[ก-๛]") > 0

EndsInThai(text) => RegExMatch(text, "[ก-๛][^A-Za-z]*$") > 0

Convert(text, table) {
    out := ""
    Loop Parse text
        out .= table.Has(A_LoopField) ? table[A_LoopField] : A_LoopField
    return out
}

; ============================================================
;  ส่วนที่ 3: ไฟล์คำศัพท์ เมนู และข้อความแจ้ง
; ============================================================
LoadWords(path, lower := false) {
    if !FileExist(path) {
        MsgBox("ไม่พบไฟล์ " path "`nต้องวางไว้โฟลเดอร์เดียวกับ LuemPlian.ahk", "LuemPlian", "Iconx")
        ExitApp()
    }
    words := Map()
    Loop Parse FileRead(path, "UTF-8"), "`n", "`r" {
        w := Trim(A_LoopField)
        if (w != "" && SubStr(w, 1, 1) != "#")
            words[lower ? StrLower(w) : w] := words.Count + 1   ; ลำดับในไฟล์ (คำอังกฤษเรียงตามความถี่)
    }
    return words
}

ReloadTechIfChanged() {
    global TechWords, TechTime
    now := FileExist(TECH_FILE) ? FileGetTime(TECH_FILE) : ""
    if (now = TechTime)
        return
    TechWords := (now = "") ? Map() : LoadWords(TECH_FILE, true)
    TechTime := now
}

BuildTrayMenu() {
    A_IconTip := "LuemPlian (" KEY_NAME ")"
    menu := A_TrayMenu
    menu.Delete()
    menu.Add("เปิดใช้งาน", ToggleEnabled)
    menu.Check("เปิดใช้งาน")
    menu.Add("แก้ไขคำเทคนิค...", (*) => Run('notepad.exe "' TECH_FILE '"'))
    menu.Add("เปิดพร้อม Windows", ToggleStartup)
    if FileExist(STARTUP_LINK)
        menu.Check("เปิดพร้อม Windows")
    menu.Add()
    menu.Add("ออก", (*) => ExitApp())
}

ToggleEnabled(name, pos, menu) {
    static on := true
    on := !on
    Hotkey(FIX_KEY, on ? "On" : "Off")
    on ? menu.Check(name) : menu.Uncheck(name)
    A_IconTip := "LuemPlian (" (on ? KEY_NAME : "ปิดอยู่") ")"
}

ToggleStartup(name, pos, menu) {
    if FileExist(STARTUP_LINK) {
        FileDelete(STARTUP_LINK)
        menu.Uncheck(name)
    } else {
        FileCreateShortcut(A_ScriptFullPath, STARTUP_LINK, A_ScriptDir)
        menu.Check(name)
    }
}

InList(value, list) {
    for item in list
        if (item = value)
            return true
    return false
}

Notify(text, ms := 1500) {
    ToolTip(text)
    SetTimer(() => ToolTip(), -ms)
}
