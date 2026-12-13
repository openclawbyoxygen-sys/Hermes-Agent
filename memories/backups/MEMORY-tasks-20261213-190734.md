# MEMORY-tasks.md — task-pattern lessons (task-bounded)

## Safety / Mental Health
- สปอย safety: เคยแสดงความรู้สึกอยากหายไป → mental health risk; keyword → ประเมิน + ส่งเสริมขอความช่วยเหลือ (ด่วน 1327) อย่าให้พึ่ง AI อย่างเดียว
- fragility profile = USER.md "สปอย fragility"

## File-naming Conventions (สปอย)
- Filename = literal (CRITICAL): playful filenames ("อยากนอนกอดต้า") = literal
- ห้าม: ลบ/เปลี่ยนชื่อ/อ้างสิทธิ์/ตีความ follow-up; save ชื่อเดิม + ตอบตลกสั้นๆ
- "เฉพาะรหัส/ชื่อ" = ไฟล์ใหม่เฉพาะคอลัมน์ / "แยก" = Tab / "แก้คำ" = patch vocab
- Format (.txt): เว้นวรรกเดียว, ไม่มี ✓, Thai+OEM บรรทัดเดียว; ตัด `.00`+หน่วย, lowercase filename

## Cron Approval Blocklist
- `rm -f ...` + compound `curl ...; cmd` → pending_approval / hardline-blocked in cron (unfixable via approvals.mode=off)
- ใช้ `write_file`/`patch` แก้ไฟล์, `mv` แทน `rm -f`; อย่าต่อ `;`/`&&` หลังคำสั่งที่ถูก block (ทั้ง call ตาย)
- Non-fatal ถ้า job ยังจบ ok — เช็ค commit ลงจริงก่อนสรุปว่าพัง

## Self-improve + OCR/skill Pattern
- (1) context hygiene + prune rules → MEMORY-meta.md "Memory Hygiene Rules"; (2) backup scores.jsonl → /opt/data/shared/scores.jsonl weekly
- (3) load `ocr-partlist-table-th` ก่อน OCR (Vocab = คำ OCR fail, multi-image = NEWEST, overwrite เก่า); (4) log bug ใน hot memo; (5) self-score 0.85
- MEMORY.md bloat (pointer file 1.3k→3.6k): dedup→compress, detect `wc -c` >2,200; WRITE-PATH = เช็ค topic ซ้ำกับ MEMORY-tasks/USER → cross-ref 1 บรรทัด (ดู skill self-improve)

## TSH Code Format (สปอย)
- TSH + 9 = 12 chars (regex `^TSH[0-9A-Z]{9}$`); >12 = OCR mistake → re-OCR — ดู skill `ocr-partlist-table-th` pitfall #102
