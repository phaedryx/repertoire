---
name: decide
description: >-
  Records a design decision as an architecture decision record (ADR) in docs/adr/, but only when it passes three tests: hard to reverse, looks like a mistake from the code alone, and chosen over an option someone seriously wanted.
  Use when a modeling or architecture choice has just been made and someone later will ask why, or when another skill suggests a decision is worth recording.
  Triggers: "ADR", "architecture decision", "record this decision", "write down why we chose", "decision record".
  Not for definitions (use `glossary`) or rules that must always hold (use `scenarios`).
---

# Decide

Owns `docs/adr/` (or the path `docs/agents/domain.md` sets). Most decisions don't deserve an ADR; a folder full of trivial ones buries the few that matter.

Read `docs/agents/domain.md` first if it exists; every path in this skill means the resolved one.

## The bar

Write an ADR only if all three hold. Check them out loud with the user:

1. **Hard to reverse.** Undoing it means a migration, a public API change, or rework across many files, and gets costlier as code and data build on it.
2. **Looks like a mistake.** A competent newcomer reading only the code would take it for a bug and try to fix it.
3. **Someone wanted the other option.** At least one other option had a serious case, and choosing this one cost something.

If any test fails, say which and suggest where the information belongs instead: a code comment for a local surprise, the PR description for a reversible choice, nowhere for an obvious one.

## The record

Follow the repo's existing ADR format if the ADR directory (`docs/adr/` unless moved) already has one. Otherwise number sequentially (`0007-package-per-jurisdiction.md`) and use:

```markdown
# 7. One package per jurisdiction

Date: 2026-11-14
Status: accepted

One paragraph: what forced a choice, what we chose, and why. Use glossary terms.

## Options
- **Chosen option**: what it costs.
- **Rejected option**: why it lost, fairly stated.

## Consequences
Only when a downstream effect isn't obvious from the decision, or when you can name what would make us revisit it.
```

Only the paragraph and the options are required. The bar guarantees an option someone seriously wanted, so there is always one to state. Leave out Consequences when it would only restate the decision; a section written only because the template has one is noise.

State the rejected option the way its strongest advocate would; an ADR that strawmans the alternative won't convince the person who reopens the debate.

Show the full draft and write it only after the user agrees.

## When the code moves on

An accepted ADR is a live claim about the code, not just history, and `drift` checks it. Never edit an accepted ADR's decision; change its status instead:

- **Replaced by a new decision.** Write the new ADR and list the old approach among its options as `- **Previous option (ADR NNNN)**: why it fit then, and what changed.`, so the reason for the change sits next to the change. Set the old one's status to `superseded by NNNN` and link both ways.
- **Dropped with no replacement** (the feature it governed is gone). Set the status to `retired YYYY-MM-DD: <one line on why>`.
- **Only renamed.** If an identifier the ADR names was renamed and the decision still holds, update the name in place and say so in the commit. That changes the wording, not the decision.
- **Fails the bar on a second look.** If an ADR was trivial from the start, propose deleting it. Git keeps it, and the commit that deletes it says why it failed the bar. The number is not reused. A folder of ADRs that only ever grows buries the ones that matter, just as a glossary does.

Propose each status change or deletion and make it only after the user agrees.
