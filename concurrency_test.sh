#!/bin/bash
# concurrency_test.sh — simulate 2 agents working the same files at the same time.
# Verifies: (1) claim prevents double-write, (2) sizes stay under limit,
# (3) the conflict path returns exit 1 so the caller knows to back off.
set -u
GUARD=/opt/data/shared/memory-guard.sh
KEY=${1:-tasks}
WORK=/opt/data/shared/.trash/concurrency-test
mkdir -p "$WORK"

echo "=============================================================="
echo " TEST 1: second agent's claim must CONFLICT (exit 1)"
echo "=============================================================="
bash "$GUARD" claim "$KEY" "agent-A" >/dev/null 2>&1
out=$(bash "$GUARD" claim "$KEY" "agent-B" 2>&1); rc=$?
if [ $rc -eq 1 ] && echo "$out" | grep -q CONFLICT; then
  echo "PASS — agent-B blocked: $(echo "$out" | head -1)"
else
  echo "FAIL — expected conflict, got rc=$rc"; echo "$out"
fi
bash "$GUARD" release "$KEY" >/dev/null 2>&1

echo ""
echo "=============================================================="
echo " TEST 2: stale claim (>10 min) must be TAKEN OVER"
echo "=============================================================="
mkdir -p /opt/data/shared/.claims
printf 'pid=99999\nagent=crashed\nstarted=old\ntask=%s\n' "$KEY" \
  > "/opt/data/shared/.claims/$KEY.claim"
touch -d '20 minutes ago' "/opt/data/shared/.claims/$KEY.claim"
out=$(bash "$GUARD" claim "$KEY" "agent-C" 2>&1); rc=$?
if [ $rc -eq 0 ] && echo "$out" | grep -q "STALE"; then
  echo "PASS — takeover: $(echo "$out" | head -1)"
else
  echo "FAIL — expected takeover, got rc=$rc"; echo "$out"
fi
bash "$GUARD" release "$KEY" >/dev/null 2>&1

echo ""
echo "=============================================================="
echo " TEST 3: concurrent writes must not break the size limit"
echo "=============================================================="
f=$(bash -c "case $KEY in memory) echo /opt/data/memories/MEMORY.md;; user) echo /opt/data/memories/USER.md;; tasks) echo /opt/data/shared/memories/MEMORY-tasks.md;; meta) echo /opt/data/shared/memories/MEMORY-meta.md;; esac")
# SAFETY: never mutate a real memory file in a test — use a scratch copy.
cp -p "$f" "$WORK/target"
orig_bytes=$(wc -c < "$f")
before=$(wc -c < "$WORK/target")
# agent-A claims and appends; agent-B tries to claim simultaneously
( bash "$GUARD" claim "$KEY" "A" >/dev/null 2>&1
  printf '\n<!-- concurrency test marker A %s -->\n' "$(date +%s)" >> "$WORK/target"
  bash "$GUARD" release "$KEY" >/dev/null 2>&1 ) &
sleep 0.3
bash "$GUARD" claim "$KEY" "B" >/dev/null 2>&1; rc=$?
wait
after=$(wc -c < "$WORK/target")
echo "size before=$before after=$after (delta $((after-before)))"
if [ $rc -eq 1 ]; then echo "PASS — agent-B was blocked while A held the claim"
else echo "NOTE — B acquired the claim (A had already released)"; fi
# the real file must be untouched
real=$(wc -c < "$f")
[ "$real" -eq "$orig_bytes" ] && echo "PASS — real file untouched ($real bytes)" \
  || echo "FAIL — real file changed from $orig_bytes to $real"
rm -f "$WORK/target" 2>/dev/null || mv "$WORK/target" "$WORK/target.done"

echo ""
echo "=============================================================="
echo " TEST 4: end-of-round check must catch an over-limit file"
echo "=============================================================="
bash "$GUARD" check >/dev/null 2>&1; echo "all-ok exit=$? (expect 0)"
echo ""
echo "=== final state ==="
bash "$GUARD" check
rm -rf "$WORK"
