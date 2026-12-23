---
name: invariants
description: >-
  Tests a domain model by walking concrete cases through it — real-looking examples with names, dates, and amounts — to find missing concepts, ambiguous terms, and the rules that must always hold (invariants), recording those rules in docs/domain/invariants.md.
  Use when designing a feature that touches core concepts, when asking whether the model handles an edge case, or when a bug suggests the model is missing something.
  Triggers: "walk through a scenario", "does the model handle", "what happens when", "edge case", "invariant", "what must always be true", "example mapping".
  Not for choosing names (use `kaleidonym`) or recording design decisions (use `decisions`).
---

# Invariants

Owns `docs/domain/invariants.md` (or the path `docs/agents/domain.md` sets). Abstract questions get abstract answers; a scenario with a named customer and a date forces the model to commit.

## Step 0 — read the model

Read `docs/agents/domain.md` first if it exists; it can move any domain doc, and every path in this skill means the resolved one. Then read the glossary, the boundaries file if present (an older repo's `docs/domain/contexts.md`, or a `contexts:` key, counts as it when there is no `boundaries.md` or `boundaries:` key), and the code for the concepts the feature touches. List the concepts in play and their relationships in a few lines, so the scenarios test the model as it is, not as remembered.

## Step 1 — write scenarios

Write three to six scenarios, each a short concrete story:

> Acme has employees in Utah and California. On March 3 they buy the Silver package. On April 10 they hire someone in Texas.

Pick them to stress the model, not to confirm it: one ordinary case, then the edge cases — zero and many, the same thing twice, something changing midway, something being undone, two territories disagreeing. If the user has a real case, use it first.

## Step 2 — walk them through

For each scenario, step by step, say which concept holds which state and which code would do what. Stop at each point where:

- **A concept is missing:** the story needs something the model has no name or table for.
- **A term is ambiguous:** two readings of a glossary term give different outcomes.
- **A rule appears:** something the story assumes must always hold ("a package belongs to exactly one jurisdiction at a time").
- **The code disagrees:** the current code would do something the user says is wrong.

Ask the user at each stop rather than guessing; the point is to surface what they know.

## Step 3 — record

Propose invariants for the invariants file (`docs/domain/invariants.md` unless moved), one per line, each with the scenario that revealed it and where it is (or isn't yet) enforced:

```markdown
- A package belongs to exactly one jurisdiction at a time. (Acme adds Texas; enforced: unique index on product_packages.jurisdiction_id)
- An employee's state is the state they work in, not where they live. (remote hire; enforced: nowhere yet)
```

"Enforced: nowhere yet" is the most useful line in the file: it is a bug waiting to happen. Write only after the user agrees.

Hand off what isn't an invariant: missing or ambiguous terms to `glossary` (as a draft entry in its format), hard design choices to `decisions`, code that disagrees to the user as a bug.
