#!/bin/bash
# memory-guard.sh — protect the 4 memory files from bloat + concurrent-writer clobber.
#
# Usage:
#   memory-guard.sh claim <memory|user|tasks|meta>   # advisory lock before editing
#   memory-guard.sh release <key>                     # release the claim
#   memory-guard.sh check                             # sizes of all 4; exit 1 if any > 2200
#   memory-guard.sh snapshot                          # append sizes to the trend log
#
# Exit codes: 0 = ok, 1 = over limit / claim conflict, 2 = usage error
#
# WHY THIS EXISTS (2026-12-13): Hermes has no agent-to-agent channel. Two agents
# editing the same memory file race with last-writer-wins. Observed: a parallel
# agent pushed USER.md 1,884 -> 2,651 (over the 2,200 limit) while this agent
# was editing MEMORY-tasks.md. Neither knew the other existed.
#
# The claim is ADVISORY, not enforced — it works because concurrent agents are
# cooperative and will read it. See references/concurrent-writer-protocol.md.

set -u
GUARD_DIR=/opt/data/shared/.claims
LOG="$GUARD_DIR/size-history.log"
LIMIT=2200

path_for() {
  case "$1" in
    memory) echo /opt/data/memories/MEMORY.md ;;
    user)   echo /opt/data/memories/USER.md ;;
    tasks)  echo /opt/data/shared/memories/MEMORY-tasks.md ;;
    meta)   echo /opt/data/shared/memories/MEMORY-meta.md ;;
    *)      echo "" ;;
  esac
}

mkdir -p "$GUARD_DIR"

cmd="${1:-}"
key="${2:-}"
target="$(path_for "$key")"

case "$cmd" in
  claim)
    [ -z "$target" ] && { echo "usage: claim <memory|user|tasks|meta>"; exit 2; }
    claim="$GUARD_DIR/$key.claim"
    if [ -f "$claim" ]; then
      age=$(( $(date +%s) - $(stat -c %Y "$claim") ))
      if [ "$age" -lt 600 ]; then
        echo "CONFLICT: $key is claimed by another agent (${age}s ago)"
        cat "$claim"
        exit 1
      fi
      echo "STALE claim on $key (${age}s old) - taking over"
    fi
    printf 'pid=%s\nagent=%s\nstarted=%s\ntask=%s\n' \
      "$$" "${HERMES_AGENT_LABEL:-unknown}" \
      "$(TZ=Asia/Bangkok date -Iseconds)" "$key" > "$claim"
    echo "claimed: $key ($(wc -c < "$target") bytes before edit)"
    ;;

  release)
    [ -z "$key" ] && { echo "usage: release <key>"; exit 2; }
    claim="$GUARD_DIR/$key.claim"
    if [ -f "$claim" ]; then
      mv "$claim" "$GUARD_DIR/.done-$key.$(date +%s)"
      echo "released: $key"
    fi
    ;;

  check)
    rc=0
    for k in memory user tasks meta; do
      f="$(path_for "$k")"
      b=$(wc -c < "$f" 2>/dev/null || echo 0)
      if [ "$b" -gt "$LIMIT" ]; then st="OVER"; rc=1; else st="ok"; fi
      printf "%-8s %6d  %s\n" "$k" "$b" "$st"
    done
    exit $rc
    ;;

  snapshot)
    {
      printf '%s ' "$(TZ=Asia/Bangkok date +%FT%T%z)"
      for k in memory user tasks meta; do
        printf '%s=%s ' "$k" "$(wc -c < "$(path_for "$k")" 2>/dev/null || echo 0)"
      done
      printf '\n'
    } >> "$LOG"
    echo "snapshot appended to $LOG"
    ;;

  *)
    echo "usage: $0 {claim|release|check|snapshot} [key]"
    exit 2
    ;;
esac
