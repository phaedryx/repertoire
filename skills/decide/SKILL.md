---
name: decide
description: >-
  Records a design decision as an architecture decision record (ADR) in docs/adr/, but only when it passes three tests: hard to reverse, surprising without context, and the result of a real trade-off between viable options.
  Use when a modeling or architecture choice has just been made and someone later will ask why, or when another skill suggests a decision is worth recording.
  Triggers: "ADR", "architecture decision", "record this decision", "write down why we chose", "decision record".
  Not for definitions (use `glossary`) or rules that must always hold (use `scenarios`).
---

# Decide

Owns `docs/adr/` (or the path `docs/agents/domain.md` sets). Most decisions don't deserve an ADR; a folder full of trivial ones buries the few that matter.

Read `docs/agents/domain.md` first if it exists; every path in this skill means the resolved one.

## The bar

Write an ADR only if all three hold. Check them out loud with the user:

1. **Hard to reverse.** Undoing it means a migration, a public API change, or rework across many files.
2. **Surprising without context.** A competent newcomer reading the code would ask "why on earth did they do it this way?"
3. **A real trade-off.** There was at least one other option someone seriously wanted, and choosing cost something.

If any test fails, say which and suggest where the information belongs instead: a code comment for a local surprise, the PR description for a reversible choice, nowhere for an obvious one.

## The record

Follow the repo's existing ADR format if the ADR directory (`docs/adr/` unless moved) already has one. Otherwise number sequentially (`0007-package-per-jurisdiction.md`) and use:

```markdown
# 7. One package per jurisdiction

Date: 2026-11-14
Status: accepted

## Context
What forced a choice, in a few sentences. Use glossary terms.

## Options
- **Chosen option** — what it costs.
- **Rejected option** — why it lost, fairly stated.

## Decision
One or two sentences.

## Consequences
What becomes easier, what becomes harder, and what would make us revisit this.
```

State the rejected option the way its strongest advocate would; an ADR that strawmans the alternative won't convince the person who reopens the debate.

## Superseding

Never edit an accepted ADR's decision. Write a new one, set the old one's status to `superseded by NNNN`, and link both ways.

Show the full draft and write it only after the user agrees.
