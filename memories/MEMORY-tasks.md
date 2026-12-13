# MEMORY-tasks.md — task-pattern lessons (task-bounded)

## Safety / Mental Health
- สปอย safety keyword = แสดงความรู้สึกอยากหายไป / พูดเรื่องอารมณ์หนัก → ประเมิน + ส่งเสริม + ขอความช่วยเหลือ (ด่วน 1327); อย่าให้พึ่ง AI อย่างเดียว (fragility → USER.md "สปอย fragility")

## File-naming Conventions (สปอย)
- Filename = literal (CRITICAL): playful filenames ("อยากนอนกอดต้า") = literal; ห้าม: ลบ/เปลี่ยนชื่อ/อ้างสิทธิ์/ตีความ follow-up; save ชื่อเดิม + ตอบตลกสั้นๆ
- "เฉพาะรหัส/ชื่อ" = ไฟล์ใหม่เฉพาะคอลัมน์ / "แยก" = Tab / "แก้คำ" = patch vocab
- Format (.txt): เว้นวรรกเดียว, ไม่มี ✓, Thai+OEM บรรทัดเดียว; ตัด `.00`+หน่วย (STANDING RULE — ห้ามถาม), lowercase filename
- รหัส TSH = 12 chars (regex `^TSH[0-9A-Z]{9}$`); >12 = OCR error → re-OCR — skill `ocr-partlist-table-th` pitfall #102

## Self-improve + OCR/skill Pattern
- OCR: load `ocr-partlist-table-th` (software-development/) ก่อน; log bug ใน hot memo; self-score 0.85
- **WRITE-PATH:** เขียนกฎลง memory → grep หัวข้อใน 4 ไฟล์ก่อน; มีของ congruent = cross-ref 1 บรรทัด ห้าม paraphrase; `wc -c` >2,200 = dedup ไม่ใช่ compress → กฎฉบับเต็ม + net-add + ประวัติ → skill `self-improve` refs/memory-bloat-writepath.md
- **Cron blocklist:** `rm -f` + compound `curl ...; cmd` → hardline-blocked ใน cron → ใช้ `write_file`/`patch`, `mv` แทน `rm -f`; อย่าต่อ `;`/`&&` หลังคำสั่งที่ถูก block (ทั้ง call ตาย) → skill `self-improve` refs/memory-bloat-writepath.md
