// เช็กว่า docs/luemplian.js ให้ผลตรงกับ tests/test_cases.tsv และพจนานุกรมใน docs/data ตรงกับตัวหลัก
// วิธีรัน: node tests/web_parity.js
const fs = require("fs"), path = require("path");
const root = path.join(__dirname, ".."), read = f => fs.readFileSync(path.join(root, f), "utf8");
const names = ["th_words", "en_words", "tech_words"];
let bad = 0;
for (const n of names)
  if (fs.existsSync(path.join(root, n + ".txt")) && read(n + ".txt") !== read(`docs/data/${n}.txt`)) { bad++; console.log(`docs/data/${n}.txt ไม่ตรงกับ ${n}.txt`); }
const engine = require("../docs/luemplian.js").LuemPlian.create(...names.map(n => read(`docs/data/${n}.txt`)));
const rows = read("tests/test_cases.tsv").trim().split("\n").slice(1).map(l => l.replace(/\r$/, "").split("\t"));
for (const [group, input, expected] of rows) {
  const got = engine.fixText(input).text;
  if (got !== expected && group !== "known-limit") { bad++; console.log(`[${group}] ${input} => ${got} (ควรเป็น ${expected})`); }
}
console.log(`${rows.length} กรณี, ผิด ${bad}`);
process.exit(bad ? 1 : 0);
