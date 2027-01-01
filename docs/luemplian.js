// LuemPlian v1.5 - logic เดียวกับ LuemPlian.ahk (ส่วนที่ 2) สำหรับช่องลองพิมพ์บนเว็บ
// ถ้าแก้ logic ใน .ahk ให้แก้ไฟล์นี้ให้ตรงกันด้วย
(function (root) {
  const MIXED = {
    "อัพload": "อัพโหลด", "อัปload": "อัปโหลด", "ดาวน์load": "ดาวน์โหลด",
    "อัพdate": "อัพเดต", "อัปdate": "อัปเดต", "อัพgrade": "อัพเกรด", "อัปgrade": "อัปเกรด",
  };
  const KEYS_EN = "`1234567890-=qwertyuiop[]\\asdfghjkl;'zxcvbnm,./" + '~!@#$%^&*()_+QWERTYUIOP{}|ASDFGHJKL:"ZXCVBNM<>?';
  const KEYS_TH = "_ๅ/-ภถุึคตจขชๆไำพะัีรนยบลฃฟหกดเ้่าสวงผปแอิืทมใฝ" + '%+๑๒๓๔ู฿๕๖๗๘๙๐"ฎฑธํ๊ณฯญฐ,ฅฤฆฏโฌ็๋ษศซ.()ฉฮฺ์?ฒฬฦ';
  const BAD_THAI = /^[ะ-ฺ็-๎ๅ]|[ิ-ฺั][ะ-ฺ]|[เ-ไ](?![ก-ฮ])|[่-๋][ิ-ฺั็-๋]|า[าำิ-ฺั็-์]|[ะำ][ะาำิ-ฺั็-์]|[ก-ฮ]์[ะ-ฺ]/;
  const WRAP = "[]{}<>`\"'";
  const SMART = { "’": "'", "‘": "'", "“": '"', "”": '"', "…": "...", "–": "-" };

  const enToTh = new Map(), thToEn = new Map();
  for (let i = 0; i < KEYS_EN.length; i++) {
    enToTh.set(KEYS_EN[i], KEYS_TH[i]);
    if (!thToEn.has(KEYS_TH[i])) thToEn.set(KEYS_TH[i], KEYS_EN[i]);
  }

  const convert = (s, map) => [...s].map(c => map.get(c) ?? c).join("");
  const hasThai = s => /[ก-๛]/.test(s);
  const endsInThai = s => /[ก-๛][^A-Za-z]*$/.test(s);
  const swap = (s, a, b) => s.split(a).join(b);
  function trim(s, chars) {
    let a = 0, b = s.length;
    while (a < b && chars.includes(s[a])) a++;
    while (b > a && chars.includes(s[b - 1])) b--;
    return s.slice(a, b);
  }
  function parseWords(text, lower) {
    const map = new Map();
    for (let w of text.replace(/^\uFEFF/, "").split(/\r?\n/)) {
      w = w.trim();
      if (w && w[0] !== "#") map.set(lower ? w.toLowerCase() : w, map.size + 1);
    }
    return map;
  }

  function create(thText, enText, techText) {
    const TH = parseWords(thText), EN = parseWords(enText), TECH = parseWords(techText, true);

    // สัดส่วนตัวอักษรที่อยู่ในคำไทยจริง 0 ถึง 1
    function thaiScore(s, wordCost = 0) {
      const n = s.length;
      if (!n) return 0;
      const best = [0];
      for (let i = 1; i <= n; i++) {
        let top = best[i - 1];
        for (let k = 1; k <= Math.min(i, 20); k++)
          if (TH.has(s.slice(i - k, i))) top = Math.max(top, best[i - k] + k - wordCost);
        best.push(top);
      }
      return best[n] / n;
    }
    function englishScore(s) {
      const total = trim(s, ".,?!()").length;
      if (!total) return 0;
      let hit = 0;
      for (const w of s.match(/[A-Za-z]+/g) || []) if (EN.has(w.toLowerCase())) hit += w.length;
      return hit / total;
    }
    const isTech = s => TECH.has(s.toLowerCase()) || TECH.has(trim(s, ".,?!()[]:;\"'").toLowerCase());

    function isCombo(s) {
      if (!/^[A-Za-z]{2,}([+/&][A-Za-z0-9]+)+$/.test(s)) return false;
      return s.split(/[+/&]/).every(p => p.length === 1 || EN.has(p.toLowerCase()) || isTech(p) || /^F\d+$/i.test(p));
    }
    function thaiCandidate(s) {
      const no = { text: s, score: 0 }, asIs = englishScore(s);
      if (asIs >= 0.8 || isTech(s) || s.length < 2) return no;
      const thai = convert(s, enToTh);
      let need = 0.7;
      if (BAD_THAI.test(thai)) {
        if (s.length < 8 || /^[A-Za-z.]+$/.test(s)) return no;
        need = 0.6;
      }
      const score = thaiScore(thai);
      return score >= need && score > asIs + 0.2 ? { text: thai, score } : no;
    }
    function undoAutoCorrect(s) {
      let plain = s;
      for (const k in SMART) plain = swap(plain, k, SMART[k]);
      const list = [plain], m = plain.match(/^([^A-Za-z]*)([A-Z])(.*)$/);
      if (m) list.push(m[1] + m[2].toLowerCase() + m[3]);
      return list;
    }
    function bracketVariants(s) {
      const list = [["", s, ""]];
      const head = (s.match(/^[[({"]+/) || [""])[0], tail = (s.match(/[\])}"]+$/) || [""])[0];
      if (head) list.push([head, s.slice(head.length), ""]);
      if (tail) list.push(["", s.slice(0, s.length - tail.length), tail]);
      if (head && tail && s.length > head.length + tail.length)
        list.push([head, s.slice(head.length, s.length - tail.length), tail]);
      return list;
    }
    function fixFromEnglish(s) {
      if (isTech(s)) return s;
      let best = s, bestScore = 0;
      for (const typed of undoAutoCorrect(s))
        for (const [head, core, tail] of bracketVariants(typed)) {
          if (!core) continue;
          const r = thaiCandidate(core);
          if (!r.score) continue;
          const rank = thaiScore(r.text, 0.05);
          if (rank > bestScore) { best = head + r.text + tail; bestScore = rank; }
        }
      return best;
    }
    function fixEnglishTail(core) {
      if (TH.has(core)) return core;
      for (let i = 2; i <= core.length - 4; i++) {
        const head = core.slice(0, i), tail = core.slice(i), eng = convert(tail, thToEn);
        if ((EN.get(eng) ?? 99999) <= 25000 && !TH.has(tail) && thaiScore(head) === 1)
          return MIXED[head + eng] ?? head + eng;
      }
      return core;
    }
    function fixFromThai(s) {
      const core = trim(s, WRAP);
      if (core.length < 2) return s;
      const eng = convert(core, thToEn), asIs = thaiScore(core);
      if (EN.has(eng.toLowerCase()) && !TH.has(core) && (asIs < 1 || eng.length >= 4)) return swap(s, core, eng);
      if (asIs < 1) {
        if (isTech(eng) || englishScore(eng) === 1 || isCombo(eng)) return swap(s, core, eng);
        if (asIs === 0 && /^[A-Z][A-Z0-9]+$/.test(eng) && /[A-Z].*[A-Z]/.test(eng)) return swap(s, core, eng);
      }
      const mixed = fixEnglishTail(core);
      if (mixed !== core) return swap(s, core, mixed);
      if (asIs < 0.6 && BAD_THAI.test(core) && /^[A-Za-z.]{5,}$/.test(eng)) return swap(s, core, eng);
      // "ข" ท้ายคำอาจเป็น "-" เช่น "ำอำืะข" = event- จึงตรวจเฉพาะส่วนหน้า
      const m = asIs < 1 && /^(.{2,}?)(ข+)$/.exec(core);
      if (m) {
        const head = fixFromThai(m[1]), w = /[A-Za-z]+$/.exec(head);
        if (head !== m[1] && w && ((EN.get(w[0].toLowerCase()) ?? 99999) <= 25000 || isTech(w[0]))) return swap(s, core, head + convert(m[2], thToEn));
      }
      return s;
    }
    function fixToken(s) {
      if (/^(https?:\/\/|www\.)|^\S+@\S+\.\S+$/i.test(s)) return s;
      return hasThai(s) ? fixFromThai(s) : fixFromEnglish(s);
    }
    function isLone(s, before) {
      if (s.length === 1) return true;
      if (hasThai(s)) return trim(s, WRAP).length === 1;
      if (/^[[({].[\])}]$/.test(s)) return true;
      return /^.\]$/.test(s) && /(^|\s)\[[^\]]*$/.test(before);
    }
    const splitScripts = s => hasThai(s) && /[A-Za-z]/.test(s) ? s.match(/[ก-๛]+|[^ก-๛]+/g) : [s];

    // คืนข้อความที่แก้แล้ว พร้อมรายละเอียดทีละคำ
    function fixText(text) {
      const items = [];
      for (const m of text.matchAll(/[ \t\r\n\f\v]+|[^ \t\r\n\f\v]+/g)) {
        if (/^[ \t\r\n\f\v]/.test(m[0])) {
          items.push({ old: m[0], now: m[0], kind: m[0].includes("\n") ? "newline" : "space" });
          continue;
        }
        for (const part of splitScripts(m[0])) {
          if (isLone(part, text.slice(0, m.index))) { items.push({ old: part, now: part, kind: "lone" }); continue; }
          const now = fixToken(part);
          items.push({ old: part, now, kind: now === part ? "keep" : endsInThai(now) ? "to-th" : "to-en" });
        }
      }
      let prev = "";
      for (const it of items) {
        if (it.kind === "space") continue;
        if (it.kind === "newline") { prev = ""; continue; }
        if (it.kind === "lone") {
          const core = trim(it.old, WRAP);
          if (prev === "to-en" && hasThai(core)) { it.now = swap(it.old, core, convert(core, thToEn)); it.kind = "to-en"; it.near = true; }
          else if (prev === "to-th" && core === "q") { it.now = swap(it.old, core, "ๆ"); it.kind = "to-th"; it.near = true; }
        }
        prev = it.kind;
      }
      return { text: items.map(i => i.now).join(""), count: items.filter(i => i.now !== i.old).length, items };
    }
    const other = s => convert(s, hasThai(s) ? thToEn : enToTh);
    return { fixText, other };
  }
  root.LuemPlian = { create, KEYS_EN, KEYS_TH };
})(typeof module === "object" ? module.exports : window);
