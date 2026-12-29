# LuemPlian: ข้อควรรู้สำหรับ Claude Code

- สคริปต์หลักคือ `LuemPlian.ahk` (AutoHotkey v2) เป็น UTF-8 with BOM และ CRLF ห้ามแปลง
- `en_words.txt` เรียงตามความถี่ ลำดับมีผลต่อ logic ห้ามเรียงใหม่
- เว็บอยู่ใน `docs/` เปิดด้วย GitHub Pages ส่วน `docs/luemplian.js` คือ logic เดียวกับ .ahk
- ถ้าแก้ logic หรือพจนานุกรม ต้องแก้ทั้งใน .ahk, `docs/luemplian.js` และ `docs/data/` แล้วรัน test ทั้งสองชุด
- กลุ่ม `known-limit` ใน `tests/test_cases.tsv` คือข้อจำกัดที่รู้อยู่แล้ว ไม่นับว่าผิด
