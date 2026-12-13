#!/bin/bash
# Simulate: what does a FRESH agent see in context, and is every rule still reachable?
echo "=============================================================="
echo "CONTEXT INJECTED EVERY TURN (fresh agent sees these):"
echo "=============================================================="

FILES="/opt/data/memories/MEMORY.md /opt/data/memories/USER.md /opt/data/shared/memories/MEMORY-tasks.md"
for f in $FILES; do
  echo ""
  echo "--- $f ($(wc -c < $f) bytes) ---"
  cat "$f"
done

echo ""
echo "=============================================================="
echo "CROSS-CHECK: rule reachable from injected context OR a skill?"
echo "=============================================================="

check() {
  local name="$1"; local needle="$2"; shift 2
  local found=""
  for p in "$@"; do
    if [ -f "$p" ] && grep -qF "$needle" "$p" 2>/dev/null; then
      found="$found ${p#/opt/data/}"
    fi
  done
  if [ -n "$found" ]; then
    printf "OK    %-42s ->%s\n" "$name" "$found"
  else
    printf "FAIL  %-42s -> NOT FOUND ANYWHERE\n" "$name"
  fi
}

OCR_SKILL="/opt/data/skills/software-development/ocr-partlist-table-th/SKILL.md"
MEM_T="/opt/data/shared/memories/MEMORY-tasks.md"
MEM_U="/opt/data/memories/USER.md"
MEM_META="/opt/data/shared/memories/MEMORY-meta.md"
REFS="/opt/data/skills/self-improve/references/memory-bloat-writepath.md"
SI="/opt/data/skills/self-improve/SKILL.md"

echo ""
echo "--- Rules that MUST survive in injected context (no skill load needed) ---"
check "TSH 12-char regex"        'TSH[0-9A-Z]{9}'       "$MEM_T"
check "Filename literal"         'Filename = literal'   "$MEM_T"
check "Format .txt no-checkmark"  'ไม่มี ✓'              "$MEM_T"
check "strip .00 + unit"          'ตัด `.00`+หน่วย'       "$MEM_T"
check "แยก = Tab"                 'แยก'                  "$MEM_T"
check "แก้คำ = patch vocab"        'patch vocab'           "$MEM_T"
check "สปอย safety 1327"          '1327'                  "$MEM_T"
check "Cron rm -f blocklist"      'rm -f'                 "$MEM_T"
check "WRITE-PATH rule"           'WRITE-PATH'            "$MEM_T"
check "fragility -> USER.md"      'สปอย fragility'        "$MEM_T" "$MEM_U"
check "context hygiene"           'Context hygiene'       "$MEM_META"

echo ""
echo "--- Rules reachable via skill load (agent must load skill) ---"
check "multi-image NEWEST"        'NEWEST'                "$OCR_SKILL"
check "เบรค->เบรก"                 'เบรค'                  "$OCR_SKILL"
check "6ตันไอ -> สตาร์ดา"          '6ตันไอ'                "$OCR_SKILL"
check "SHORT: filename literal"   'Filename = literal'   "$OCR_SKILL"
check "TSH pitfall #102"          'pitfall #102'          "$OCR_SKILL"
check "Cron blocklist detail"     'rm -f'                 "$REFS"
check "safety protocol detail"    '1327'                  "$REFS"
check "write-path full rule"      'write-path'            "$REFS" "$SI"

echo ""
echo "=============================================================="
echo "CHAR BUDGET (context injected every turn)"
echo "=============================================================="
tot=0
for f in $FILES; do
  b=$(wc -c < $f); tot=$((tot+b))
  if [ "$b" -le 2200 ]; then st="OK"; else st="OVER"; fi
  printf "%-42s %6d bytes  limit 2200  %s\n" "$f" "$b" "$st"
done
printf "%-42s %6d bytes\n" "TOTAL injected" "$tot"
