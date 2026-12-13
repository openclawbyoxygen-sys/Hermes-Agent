# Shared Intent — จุดประสงค์ร่วมของทุก agent ที่ทำงานพร้อมกัน

Created 2026-12-13. This file is the **single source of truth for WHAT we are
trying to achieve**. Every agent — interactive session, delegated subagent, or
cron — reads this before touching shared files.

**Why this exists:** on 2026-12-13 two agents edited the same memory files
concurrently and collided (USER.md 1,884 → 2,651; duplicate SKILL.md entries).
Neither was wrong individually — each was optimizing its own local goal. The
fix is not only locking; it is giving every agent the same goal to optimize.

---

## 1. The standing goal (read this first)

**Build a self-improving Hermes Agent** that:
1. Remembers continuously (memory + skills + KB, all RAG-loaded)
2. Auto-pushes KB to GitHub
3. Runs its cron pipeline on Bangkok time
4. **Never loses a user's rule** and never silently duplicates one

**Current phase (2026-12-13):** memory infrastructure hardening. The bloat
disease (8 recurrences in 8 weeks) has been addressed at the write path; the
remaining work is proving the fix holds and preventing concurrent-writer
collisions.

---

## 2. Non-negotiable invariants (every agent, every time)

These are the rules that MUST hold after any agent finishes. If you break
one, another agent will silently inherit the damage.

| # | Invariant | Where it lives | Why |
|---|---|---|---|
| I1 | All 4 memory files ≤ 2,200 bytes | `/opt/data/memories/MEMORY.md`, `USER.md`, `/opt/data/shared/memories/MEMORY-tasks.md`, `MEMORY-meta.md` | Hermes hard limit — `memory()` errors at 2,200 |
| I2 | No rule duplicated across memory files | all 4 | the pointer file + the source file = double-loading |
| I3 | Every rule has a trigger + a path | memory files | a rule nobody can find is functionally dead |
| I4 | Every skill `references/` file is listed in its SKILL.md | `self-improve`, `hot-catch`, `ocr-partlist-table-th` | an unlisted reference is invisible |
| I5 | Git is committed after shared-file changes | `/opt/data/shared` | recovery point + conflict detection |
| I6 | A rule that says "don't ask the user" is labelled STANDING RULE | memory files | behaviour without authority → agent asks anyway |

---

## 3. How to coordinate (mandatory for any agent touching shared files)

### Step 1 — Check the intent board
```bash
cat /opt/data/shared/hot/SHARED-INTENT.md    # ← you are here
ls /opt/data/shared/.claims/*.claim 2>/dev/null
```

### Step 2 — Claim the file
```bash
bash /opt/data/shared/memory-guard.sh claim <memory|user|tasks|meta> "<your task in one line>"
```
**Single source of truth:** `/opt/data/shared/memory-guard.sh`. The copy at
`/opt/data/skills/self-improve/scripts/memory-guard.sh` is a **symlink** to the
same file — there is only one script (fixed 2026-12-13 after two divergent
copies were found, each doc pointing at a different one).

| Exit | Meaning | Action |
|---|---|---|
| 0 | you got the claim | proceed |
| 1 | **CONFLICT** — another agent holds it | **Do not write anyway.** Wait, or split the work into a *new* file and let the other agent's file point to it |
| 2 | usage error | fix the arguments |

A claim older than 10 minutes is stale (crashed agent) → the script reports
`STALE … taking over` and lets you proceed.

> ⚠️ **Don't pipe the claim command.** `bash memory-guard.sh claim tasks | head`
> returns *head's* exit code, not the script's — the conflict signal is lost.
> Use `out=$(...); rc=$?` without a pipe.

### Step 3 — Re-read immediately before writing
`patch` warns "was modified since you last read it on disk" when a peer wrote.
**Re-read and reconcile — never overwrite blind.**

### Step 4 — Write, then verify
```bash
bash /opt/data/shared/memory-guard.sh release <key>
bash /opt/data/shared/memory-guard.sh check          # all 4 under limit? must exit 0
bash /opt/data/shared/memory-guard.sh snapshot
git -C /opt/data/shared diff HEAD --stat             # ← HEAD, not plain diff
```

### Step 5 — Commit
```bash
cd /opt/data/shared && git add -A && git commit -m "..."
```
Use `git add -A` — the coordination infra (guard script, SHARED-INTENT.md,
`.claims/`) lives outside `memories/` and would stay untracked otherwise.

> **Note:** the 0-byte `.lock` files that used to sit next to MEMORY.md /
> USER.md were **removed on 2026-12-13** — they were 2026-07-02 artifacts, not
> a working lock. Don't treat them as one (they no longer exist).

---

## 4. Division of labour (avoid duplicate work)

| Scope | Owner | Don't touch |
|---|---|---|
| Memory files (4) | whoever claims it — one at a time | others read-only until claim succeeds |
| `self-improve` skill + its references | the agent doing memory work | other agents: use it, don't edit it |
| `ocr-partlist-table-th` skill | the agent doing OCR work | other agents: add vocab, don't restructure pitfalls |
| `hot-catch` + hot memo | session-start agent | others append only if not editing |
| KB ingest (`daily-kb`) | cron only | never hand-edit KB folders |

**Rule:** if your change would touch a file another agent plausibly wants,
**prefer a new file + a cross-ref** over editing the shared one. Cross-refs are
cheap; merge conflicts are not.

---

## 5. The split rule (what stays in memory vs. what moves)

| Stays in memory (loaded every turn) | Moves to skill `references/` |
|---|---|
| Trigger — when to think about it | History, incident narratives, dates |
| Path — which skill + which reference file | Full protocol text |
| Operative tokens — regex, flag, path, one-word gotcha | Explanations of *why* |
| The rule in 1 compressed sentence | The rule in full detail |

**Never ADD to a memory file during a compact round.** A cross-ref you add
must be strictly shorter than what it replaces. Pointer-shortening is
zero-sum; only *deleting lines* counts.

Full procedure: skill `self-improve` → `references/memory-extraction-to-skill-references.md`

---

## 6. Known pitfalls (2026-12-13 incident record)

1. **Concurrent write, no lock** → last-writer-wins. USER.md went 1,884 → 2,651
   mid-round. Fix: claim protocol + end-of-round `wc -c` on all 4 files.
2. **Duplicate SKILL.md reference entries** — two agents added the same
   reference line. Fix: after editing SKILL.md, verify each reference appears
   exactly once (`grep -c` per file).
3. **`patch` line fusion** — `patch(mode="replace")` on the last block of a file
   without a trailing newline silently concatenates two lines. Symptom:
   `...validated.+- \`references/...\``. Fix: use `write_file` for whole-file
   rewrites; always `wc -c` after.
4. **Net-add trap** — adding a rule without cutting anything grew the file
   2,348 → 3,114 in one round. Fix: write-path rule (grep topic first).
5. **Lost operative tokens** — replacing a pointer line dropped "sed
   longest-match" and "python3 -c blocked". Fix: keep operative tokens in the
   pointer, or in the destination file, and audit with the reachability script.

Full protocol: skill `self-improve` → `references/concurrent-writer-protocol.md`

---

## 7. Self-check before you finish

```bash
bash /opt/data/shared/memory-guard.sh check    # I1 — must exit 0
# I2: topic-level dedup scan (grep won't catch paraphrases)
# I3: every rule you added has a trigger + a path
# I4: every reference file you created is listed in its SKILL.md
# I5: git committed
```

Report to the user: what you changed, what you moved, what you verified, and
**an honest note if you hit any of the pitfalls above**. The user explicitly
values knowing the guard rails are load-bearing, not decorative.

---

## 8. Related

- `/opt/data/shared/hot/INDEX.md` — session state, open issues, decisions
- `/opt/data/shared/memory-guard.sh` — claim / check / release / snapshot
- skill `self-improve` → `references/memory-bloat-writepath.md` — the write-path rule
- skill `self-improve` → `references/memory-restructure-verification.md` — how to PROVE a restructure didn't break anything
- skill `self-improve` → `references/concurrent-writer-protocol.md` — the claim protocol in detail
