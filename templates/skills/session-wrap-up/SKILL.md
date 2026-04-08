---
name: wrap-up
description: >
  Session wrap-up skill that extracts important information from the current
  conversation and saves it to project memory files before clearing. Use this
  skill whenever the user says "wrap up", "收工", "准备clear", "session wrap-up",
  or indicates they want to end the current session and preserve important
  context. Also trigger when the user mentions context is getting full, running
  out of context, or reaching 50%. This skill should be used even if the user
  just says "wrap" or "wu" as shorthand.
disable-model-invocation: true
---

# Session wrap-up

Extracts all valuable information from the current conversation and saves it
to the project's memory system before the session is cleared. After wrap-up,
a new session should pick up exactly where this one left off.

## Modes

- `/wrap-up` or `/wrap-up full` — Full wrap-up (default)
- `/wrap-up quick` — Quick mode: only context.md + experiment_log.md + commit

## Full wrap-up procedure

### Phase 1: Scan and extract

Review the ENTIRE conversation from beginning to end. Categorize every piece
of valuable information into these buckets:

**Decisions**: Any moment where a direction was chosen over alternatives.
Look for "let's go with", "I think we should", "decided to", or implicit
decisions where one approach was pursued over another. For each, capture:
what was decided, alternatives considered, reasoning, and supporting evidence.

**Direction changes**: Shifts in project goals, priorities, or approach.
These may invalidate existing ACTIVE decisions — flag them.

**Experiment results**: Any experiment, test, or benchmark run in this
session, including partial or failed ones. Capture config, metrics, findings.

**Literature and references**: Papers, URLs, tools, repos, or external
sources mentioned. Include why they were relevant.

**Insights and analysis**: Valuable reasoning chains, analysis frameworks,
physical/mathematical intuitions, or "aha moments" not captured by a simple
decision or experiment record. These are often the most valuable things
to preserve — the kind of analytical passages that would be painful to
reconstruct from scratch.

**Uncategorized valuable insights**: Interesting ideas, analysis frameworks,
cross-project associations, physical/mathematical intuitions, or any
information that is clearly valuable but doesn't fit into decisions,
experiments, references, or known issues. These go into docs/notes.md.

**New issues**: Bugs, pitfalls, gotchas discovered during this session.

**Resolved issues**: Previously known issues that were fixed or confirmed
no longer relevant.

**Todo changes**: Tasks completed, new tasks identified, priority shifts.

### Phase 2: Present summary for confirmation

Before writing any files, present a structured summary:

```
## Session wrap-up summary

**Decisions to record** (→ decisions.md):
- DEC-XXX: [one-line description]

**Decisions to update**:
- DEC-XXX → SUPERSEDED/REVERTED: [reason]

**Experiments to log** (→ experiment_log.md):
- EXP-XXX: [one-line result]

**References found** (→ references.md):
- [title/source]

**Issues** (→ known_issues.md):
- New: [description]
- Resolved: [description]

**Key insights** (→ session summary):
- [insight not captured above]

**Notes** (→ notes.md):
- [uncategorized but valuable items]

**Context updates**:
- Recent work: [additions]
- Todos completed: [list]
- New todos: [list]
- Open questions: [new/resolved]

Does this look complete? Say "go" to proceed, or tell me what to
add/remove/change.
```

Wait for confirmation. If user says "go", "ok", "确认", "looks good", "没问题",
or similar, proceed. If they add or remove items, incorporate changes then
proceed.

### Phase 3: Write to files

Execute updates in this order:

**1. docs/decisions.md**

New decisions — append:
```markdown
## DEC-[NNN]: [Short title] ([date])
**Status**: ACTIVE
**Supersedes**: DEC-XXX (if applicable)
**Context**: [What prompted this decision]
**Options considered**:
- Option A: [description]
- Option B: [description]
**Reasoning**: [Why chosen]
**Evidence**: [Supporting experiment/analysis]
```

Superseded — update status line to:
`**Status**: SUPERSEDED by DEC-[NNN]`

Reverted — update status line to:
`**Status**: REVERTED — [reason]`

Always read the file first to determine the next DEC number.

Sliding window: count non-ACTIVE entries. If >5, move oldest to
docs/decisions_archive.md (preserve full content, don't summarize).

**2. docs/experiment_log.md**

Append new experiments using the project's template. If old entries have
conclusions invalidated by this session's work, add:
`**Note**: Conclusions superseded by EXP-XXX`

Sliding window: if >20 total entries, move oldest to
docs/experiment_archive.md.

**3. docs/references.md**

Append to "Active references" section. If any existing reference was
found inapplicable this session, add `**Update**: [reason]` line.

Sliding window: if Active section >20, ask user which to move to Archive
(don't auto-move without asking).

**4. .claude/rules/known_issues.md**

New issues: add as `**Status**: Active`.
Resolved: update to `**Status**: Resolved ([reason])`.

**4.5 docs/notes.md**

Append uncategorized insights. Each entry format:
```markdown
## [date] — [short title]
[Content]
Found during: [which discussion/experiment]
```

Periodically (every ~5 sessions), review notes.md and move items that now
have a clear category to their proper files (decisions.md, references.md,
known_issues.md, etc.).

**5. docs/context.md**

Update all sections:
- "Recent work": add entries, enforce max 7 (overflow → progress_report.md)
- "Active task": clear if done, set if new
- "Todo": remove completed, add new, reorder priorities
- "Open questions": add new, remove answered
- "Key decisions": update pointer list to ACTIVE decisions

**6. docs/sessions/[YYYY-MM-DD]_[topic].md**

Generate session summary:
```markdown
# Session: [date] — [main topic]

## What was discussed
[2-3 sentence summary]

## Decisions made
- DEC-XXX: [brief]

## Experiments run
- EXP-XXX: [brief result]

## Key insights
[Valuable analysis, reasoning chains, frameworks — the stuff that's
painful to reconstruct. This is the most important section.]

## Open threads
[Unresolved questions carried forward]
```

Sliding window: if >10 session files, suggest merging same-topic sessions
into docs/topics/[topic].md (ask before merging).

**7. Git commit**

```bash
git add -A
git commit -m "wrap-up [date]: [1-line summary]"
```

Capture the commit hash from the output.

### Phase 4: Interactive completion + session backup

Run the completion script with the commit hash:

```bash
bash .claude/skills/session-wrap-up/scripts/wrap-complete.sh [COMMIT_HASH]
```

The script automatically:
1. Finds the current session's jsonl file from ~/.claude/projects/
2. Copies it to docs/sessions/raw/[timestamp]_session.jsonl as a backup
   (this preserves the full raw conversation before /clear)
3. Displays a completion summary with commit hash and backup path
4. Waits for the user to press Enter, then prompts them to type `/clear`

## Quick wrap-up procedure

When invoked as `/wrap-up quick`:

1. Update docs/context.md (recent work, todos, active task)
2. Append any experiments to docs/experiment_log.md
3. git add -A && git commit -m "quick wrap-up [date]"
4. Run the completion script:
   ```bash
   bash .claude/skills/session-wrap-up/scripts/wrap-complete.sh [COMMIT_HASH]
   ```

Skip: decisions review, session summary, references, known issues,
sliding window checks.

## Guidelines

- **Scan the FULL conversation.** Don't skip early parts — important
  decisions often happen at the start and get forgotten by the end.

- **Preserve reasoning chains.** The WHY behind a decision is more
  valuable than the WHAT. Future sessions need reasoning to make
  informed follow-up decisions. If the conversation contains a
  detailed analytical passage (like a model complexity comparison
  or a physical interpretation of results), capture its essence
  in the session summary's "Key insights" section.

- **Don't fabricate.** Only extract what's actually in the conversation.
  If unsure whether something is important, include it in the Phase 2
  summary for the user to confirm or remove.

- **Detect direction changes.** If the conversation pivoted from plan A
  to plan B, ensure plan A is marked SUPERSEDED, not left ACTIVE
  alongside plan B.

- **Number continuity.** Always read existing files to find the highest
  DEC-NNN or EXP-NNN number before adding new entries. Never reuse
  or guess numbers.

- **Don't skip the confirmation step (Phase 2).** Even if the user seems
  in a hurry, showing the summary first prevents silent data loss or
  mischaracterized decisions. The only exception is quick mode.
