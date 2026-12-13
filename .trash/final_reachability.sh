#!/bin/bash
# final_reachability.sh — verify every rule/token is reachable after the restructure.
echo "=============================================================="
echo " A. Tokens that MUST be in injected context (4 memory files)"
echo "=============================================================="
check() {
  local name="$1"; local needle="$2"; shift 2
  local found=""
  for p in "$@"; do
    [ -f "$p" ] && grep -qiF "$needle" "$p" 2>/dev/null && found="$found $(basename $p)"
  done
  if [ -n "$found" ]; then printf "OK    %-30s ->%s\n" "$name" "$found"
  else printf "FAIL  %-30s -> NOT IN CONTEXT\n" "$name"; fi
}
MT=/opt/data/shared/memories/MEMORY-tasks.md
MM=/opt/data/memories/MEMORY.md
MU=/opt/data/memories/USER.md
META=/opt/data/shared/memories/MEMORY-meta.md
check "TSH 12-char regex"      'TSH[0-9A-Z]{9}'      "$MT"
check "Filename literal"       'Filename = literal'  "$MT"
check "Format .txt no ✓"       'ไม่มี ✓'             "$MT"
check "strip .00 + unit"       'ตัด `.00`+หน่วย'     "$MT"
check "STANDING RULE label"    'STANDING RULE'       "$MT"
check "แยก = Tab"               'แยก'                "$MT"
check "แก้คำ = patch vocab"      'patch vocab'         "$MT"
check "สปอย safety 1327"        '1327'                "$MT"
check "Cron rm -f blocklist"    'rm -f'               "$MT"
check "WRITE-PATH rule"         'WRITE-PATH'          "$MT"
check "concurrent-writer rule"  'คู่ขนาน'             "$MM"
check "memory-guard script"     'memory-guard.sh'     "$MM"
check "fragility -> USER.md"    'สปอย fragility'      "$MT" "$MU"
check "context hygiene"         'Context hygiene'     "$META"

echo ""
echo "=============================================================="
echo " B. Tokens reachable via SKILL (agent must load the skill)"
echo "=============================================================="
OCR=/opt/data/skills/software-development/ocr-partlist-table-th/SKILL.md
SI=/opt/data/skills/self-improve/SKILL.md
REFS=/opt/data/skills/self-improve/references
check "multi-image NEWEST"      'NEWEST'              "$OCR"
check "เบรค->เบรก"               'เบรค'                "$OCR"
check "6ตันไอ -> สตาร์ดา"        '6ตันไอ'              "$OCR"
check "TSH pitfall #102"        'pitfall #102'        "$OCR"
check "K-/RH- regex (new)"      'pitfall #144'        "$OCR"
check "sed longest-match (new)" 'longest-match'       "$OCR"
check "tab anchor (new)"        'anchor'              "$OCR"
check "python3 -c blocked"      'python3 -c'          "$OCR" "$SI"
check "PDF pymupdf"             'pymupdf'             "$OCR"
check "TSV split"               'TSV'                 "$OCR"
check "vocab path"              'thai-auto-parts-vocab' "$OCR"
check_ref() {
  local name="$1"; local needle="$2"
  local found=""
  for p in "$REFS"/*.md; do
    [ -f "$p" ] && grep -qiF "$needle" "$p" 2>/dev/null && found="$found $(basename "$p")"
  done
  if [ -n "$found" ]; then printf "OK    %-30s ->%s\n" "$name" "$found"
  else printf "FAIL  %-30s -> NOT IN REFS\n" "$name"; fi
}
check_ref "safety protocol"   '1327'
check_ref "backup pattern"    'auto-delete'
check_ref "cron blocklist"    'rm -f'
check_ref "write-path rule"   'write-path'
check_ref "verification"      'NO RULE FOUND'
check_ref "claim protocol"    'claim'

echo ""
echo "=============================================================="
echo " C. Memory file sizes (limit 2200)"
echo "=============================================================="
for f in "$MM" "$MU" "$MT" "$META"; do
  b=$(wc -c < "$f")
  [ "$b" -le 2200 ] && st="ok" || st="OVER"
  printf "%-42s %6d  %s\n" "$(basename $f)" "$b" "$st"
done

echo ""
echo "=============================================================="
echo " D. Skill reference integrity (each file has a SKILL.md entry)"
echo "=============================================================="
for r in "$REFS"/*.md; do
  n=$(basename "$r")
  c=$(grep -c "$n" "$SI")
  [ "$c" -ge 1 ] && st="listed" || st="NOT LISTED"
  printf "%-46s %s\n" "$n" "$st"
done
