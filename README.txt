LuemPlian (ลืมเปลี่ยน) v1.5 - แก้ข้อความที่พิมพ์ผิดภาษา ไทย <-> อังกฤษ
สร้างโดย Wiputpong K. ร่วมกับ Claude

ติดตั้ง
1. เปิด PowerShell แล้วพิมพ์:  winget install AutoHotkey.AutoHotkey
   (หรือโหลด v2 จาก https://www.autohotkey.com)
2. แตกไฟล์ zip แล้ววางโฟลเดอร์ LuemPlian ไว้ที่ถาวร เช่น Documents
3. ดับเบิลคลิก LuemPlian.ahk จะมีไอคอนตัว H สีเขียวข้างนาฬิกา
4. ถ้าอยากให้เปิดเองทุกครั้ง คลิกขวาที่ไอคอน > เปิดพร้อม Windows

วิธีใช้
1. คลุมข้อความ (Ctrl+A = ทั้งหมด, Shift+Home = ทั้งบรรทัด)
2. กด Alt+Q แล้วปล่อยปุ่ม
3. ถ้าแก้ผิด กด Ctrl+Z

ลองกับข้อความนี้:  g=jodkirb,rNc[[ouh firmware nRF52840

ปรับแต่ง
- เพิ่มคำเทคนิค: คลิกขวาที่ไอคอน > แก้ไขคำเทคนิค... แล้ว Save
- เปลี่ยนปุ่มลัด: แก้ FIX_KEY ด้านบนของ LuemPlian.ahk แล้วเปิดสคริปต์ใหม่

ข้อจำกัด
- ข้อความที่วางกลับเป็นข้อความธรรมดา ตัวหนาหรือสีใน Word จะหาย
- รูปแบบแป้น: ไทยเกษมณี และอังกฤษ US เท่านั้น
- ไม่ทำงานใน terminal และในโปรแกรมที่เปิดแบบ Administrator
- ถ้าเปิด Clipboard History (Win+V) ไว้ ข้อความที่แก้จะอยู่ในประวัติด้วย
- ถ้าวางแล้วได้ข้อความเก่า ให้เพิ่ม PASTE_WAIT เป็น 600

ที่มาของพจนานุกรม
- th_words.txt: PyThaiNLP (CC0 1.0) https://github.com/PyThaiNLP/pythainlp
- en_words.txt: ดัดแปลงจาก wordfreq โดย Robyn Speer (CC BY-SA 4.0)
  https://github.com/rspeer/wordfreq
  ตัดคำย่อหายากที่ชนกับคำไทยออก เช่น mew (ทำไม)
