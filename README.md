# LuemPlian (ลืมเปลี่ยน)

**Fix text typed in the wrong Thai/English keyboard layout on Windows.** Select the text, press `Alt+Q`, and only the wrong words change, even in sentences that mix both languages. Built with AutoHotkey v2.

🔗 **Website and live demo:** https://wiputpong-k.github.io/luemplian/

## The problem

If you switch between Thai and English, it is easy to forget to change the keyboard layout and have to delete and retype. LuemPlian ("forgot to switch" in Thai) fixes the text without retyping, and leaves words that are already correct alone.

| What was typed | After Alt+Q |
|---|---|
| `g=jodkirb,rNc[[ouh firmware nRF52840` | เช่นการพิมพ์แบบนี้ firmware nRF52840 |
| `กนไืสนฟก ไฟล์` | download ไฟล์ |
| `กด [ฟสะ ๙ ๆ]` | กด [alt + q] |
| `อัพสนฟก` | อัพโหลด |

## Install

Works on Windows 10 and 11.

1. Open PowerShell and install AutoHotkey v2: `winget install AutoHotkey.AutoHotkey`
2. Download `LuemPlian.zip` from [Releases](https://github.com/wiputpong-k/luemplian/releases), extract it, and put the folder somewhere permanent
3. Double-click `LuemPlian.ahk`
4. To start it automatically, right-click the icon near the clock and choose "เปิดพร้อม Windows" (Start with Windows)

To use it, select text and press `Alt+Q`. If you don't like the result, press `Ctrl+Z`. Read more in the PDF manual: [English](docs/manual-en.pdf) or [Thai](docs/manual-th.pdf).

## How it works

```mermaid
flowchart TD
    A["Select text + Alt+Q"] --> B["Copy the text and remember the old clipboard"]
    B --> C["Split into words"]
    C --> D["Read each word 2 ways: as typed / layout converted"]
    W[("Dictionaries<br/>Thai, English, technical")] --> D
    D --> E{"Does the converted<br/>word make more sense?"}
    E -->|Yes| F["Fix the word"]
    E -->|"No, or unclear"| G["Keep it"]
    F --> H["Check the preceding word to fix single letters"]
    G --> H
    H --> I["Paste over, switch the keyboard, and restore the clipboard"]
```

## Settings

- **Technical words:** add them to `tech_words.txt`, one per line. Changes take effect immediately
- **Hotkey (`FIX_KEY`) and mixed Thai-English loanwords (`MIXED_WORDS`):** edit the top of `LuemPlian.ahk`, then restart the script

## Limitations

- Supports only the Thai Kedmanee and US English layouts
- Pastes back as plain text, so bold or color may be lost
- Does not work in terminals or in programs running as Administrator
- `Alt+Q` conflicts with the command search box in Word and Excel
- Short words that mean something in both languages may be fixed wrongly or not at all

The script does not connect to the internet and does not record what you type.

## Tests

```powershell
powershell -ExecutionPolicy Bypass -File tests\run_tests.ps1
node tests\web_parity.js   # if you have Node.js: checks that the website matches the test cases
```

Running the tests closes any running LuemPlian. Double-click `LuemPlian.ahk` again afterwards.

## Similar tools

[PimPid](https://winget.ragerworks.com/package/anasedf.PimPid), [GaeKai](https://winget.ragerworks.com/package/piyawaterrors.GaeKai), [thaikeyfix](https://winget.ragerworks.com/package/nitichote@dev.thaikeyfix), [RightLang](https://droidsans.com/tips-rightlang-th-eng-convert/)

## Author and license

Created by Wiputpong K. with Claude. The code uses the [MIT License](LICENSE). The dictionaries from PyThaiNLP and wordfreq keep their original licenses. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
