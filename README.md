# LuemPlian (ลืมเปลี่ยน)

**Fix text typed in the wrong Thai/English keyboard layout on Windows.** Select the text, press `Alt+Q`, and only the wrong words change, even in sentences that mix both languages. Built with AutoHotkey v2.

🔗 **เว็บและช่องลองพิมพ์ / Website and live demo:** https://wiputpong-k.github.io/luemplian/

## ปัญหาที่แก้

คนที่พิมพ์ไทยสลับอังกฤษมักลืมเปลี่ยนภาษา แล้วต้องลบพิมพ์ใหม่ LuemPlian แก้ให้โดยไม่ต้องลบ และไม่ไปยุ่งกับคำที่ถูกอยู่แล้ว

| ที่พิมพ์มา | หลังกด Alt+Q |
|---|---|
| `g=jodkirb,rNc[[ouh firmware nRF52840` | เช่นการพิมพ์แบบนี้ firmware nRF52840 |
| `กนไืสนฟก ไฟล์` | download ไฟล์ |
| `กด [ฟสะ ๙ ๆ]` | กด [alt + q] |
| `อัพสนฟก` | อัพโหลด |

## ติดตั้ง

ใช้ได้กับ Windows 10 และ 11

1. เปิด PowerShell แล้วลง AutoHotkey v2: `winget install AutoHotkey.AutoHotkey`
2. โหลด `LuemPlian.zip` จาก [Releases](https://github.com/wiputpong-k/luemplian/releases) แตกไฟล์ แล้ววางโฟลเดอร์ไว้ที่ถาวร
3. ดับเบิลคลิก `LuemPlian.ahk`
4. ถ้าอยากให้เปิดเอง คลิกขวาที่ไอคอนข้างนาฬิกา แล้วเลือก "เปิดพร้อม Windows"

วิธีใช้: คลุมข้อความ กด `Alt+Q` ถ้าผลไม่ถูกใจกด `Ctrl+Z` อ่านเพิ่มใน [คู่มือ PDF](docs/manual-th.pdf)

## ทำงานอย่างไร

```mermaid
flowchart TD
    A["คลุมข้อความ + Alt+Q"] --> B["copy ข้อความ และจำ clipboard เดิม"]
    B --> C["แยกทีละคำ"]
    C --> D["อ่าน 2 แบบ: ตามที่พิมพ์ / แปลงแป้น"]
    W[("พจนานุกรม<br/>ไทย อังกฤษ เทคนิค")] --> D
    D --> E{"แบบแปลง<br/>มีความหมายกว่า?"}
    E -->|ใช่| F["แก้คำนั้น"]
    E -->|"ไม่ หรือไม่ชัดเจน"| G["คงเดิม"]
    F --> H["ดูคำข้างหน้า เพื่อแก้ตัวอักษรเดี่ยว"]
    G --> H
    H --> I["วางทับ สลับคีย์บอร์ด และคืน clipboard"]
```

## ตั้งค่า

- **คำเทคนิค:** เพิ่มใน `tech_words.txt` บรรทัดละ 1 คำ มีผลทันที
- **ปุ่มลัด (`FIX_KEY`) และคำทับศัพท์ (`MIXED_WORDS`):** แก้ด้านบนของ `LuemPlian.ahk` แล้วเปิดสคริปต์ใหม่

## ข้อจำกัด

- รองรับแป้นไทยเกษมณีกับอังกฤษ US เท่านั้น
- วางกลับเป็นข้อความธรรมดา ตัวหนาหรือสีอาจหาย
- ไม่ทำงานใน terminal และโปรแกรมที่เปิดแบบ Administrator
- ปุ่ม `Alt+Q` ซ้ำกับช่องค้นหาคำสั่งใน Word และ Excel
- คำสั้นที่มีความหมายทั้งสองภาษาอาจแก้ผิดหรือไม่แก้

สคริปต์ไม่ต่ออินเทอร์เน็ต และไม่บันทึกสิ่งที่พิมพ์

## ทดสอบ

```powershell
powershell -ExecutionPolicy Bypass -File tests\run_tests.ps1
node tests\web_parity.js   # ถ้ามี Node.js: เช็กว่าเว็บให้ผลตรงกับชุดทดสอบ
```

การทดสอบจะปิด LuemPlian ที่เปิดอยู่ ต้องดับเบิลคลิก `LuemPlian.ahk` ใหม่หลังทดสอบ

## เครื่องมือที่คล้ายกัน

[PimPid](https://winget.ragerworks.com/package/anasedf.PimPid), [GaeKai](https://winget.ragerworks.com/package/piyawaterrors.GaeKai), [thaikeyfix](https://winget.ragerworks.com/package/nitichote@dev.thaikeyfix), [RightLang](https://droidsans.com/tips-rightlang-th-eng-convert/)

## ผู้สร้างและสัญญาอนุญาต

สร้างโดย Wiputpong K. ร่วมกับ Claude โค้ดใช้ [MIT License](LICENSE) ส่วนพจนานุกรมจาก PyThaiNLP และ wordfreq ใช้สัญญาตามต้นฉบับ ดู [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)
