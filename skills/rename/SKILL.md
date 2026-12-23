---
name: rename
description: >-
  Carries out a rename that has already been decided, across code, schema, routes, copy, and docs, in reviewable steps: measures the blast radius, plans what changes now versus later, keeps old names working where outside callers depend on them, and proposes the matching glossary update.
  Use after a new name is chosen (often by `kaleidonym`) and the user wants it applied.
  Triggers: "do the rename", "apply the rename", "rename X to Y everywhere", "carry out the rename", "migrate X to Y".
  Not for choosing the name (use `kaleidonym`) or deciding whether a term is right (use `glossary`).
---

# Rename

Turns an agreed name into a change. The name is not up for debate here; if the user is still choosing, stop and send them to `kaleidonym`.

## Step 1 — measure

`rg` the old name in every form it takes (snake, camel, Pascal, plural, kebab in routes and CSS, SCREAMING in constants) and sort the hits into layers:

| Layer | Examples | Why it matters |
|---|---|---|
| Persisted | table and column names, enum values stored as strings, serialized class names, event names, cache keys | Data already written under the old name |
| Public | API fields, routes, webhooks, URLs, analytics events | Callers you don't control |
| Internal code | classes, methods, variables, files, tests | Changes in one PR |
| Copy | locale files, UI strings, emails | What customers read |
| Docs | glossary, ADRs, READMEs, comments | ADRs belong to `decisions`: list the accepted ones whose decision names the old identifier and hand them over; the rest keep the old name as history |

Report counts per layer before changing anything.

## Step 2 — plan

Propose an ordered plan and get agreement on it. Defaults:

- **Internal code and copy** change in one step.
- **Persisted names** change only with a migration, and only if the user wants them changed; leaving a table under its old name with a mapping in the model is a legitimate end state. Say which this plan does.
- **Public names** get an alias or a deprecation period, never a hard switch, unless the user confirms no outside caller exists.
- **Each step is reviewable on its own**, so a reviewer can follow it and a revert stays small. If the user wants commits, make one per step; don't commit unasked.

## Step 3 — change

Work layer by layer in the planned order. Run the test suite after each layer and stop on the first failure rather than pushing through. If the repo has no suite, say so before starting; the Step 4 sweep is then the only check, so read every remaining hit. Prefer the language's refactoring tools or LSP rename over text replacement where they exist; when replacing text, review each hit, because the old name inside a longer identifier or an unrelated sentence is a false match.

## Step 4 — sweep and hand off

- `rg` the old name again and report every remaining hit with the reason it stays (alias, ADR, migration, deliberate).
- Propose the glossary change for `glossary` to apply, written as the full entry in the glossary's format: the new term with its `_Code:_` updated, and the old name on `_Avoid:_` with a short reason. Don't write `GLOSSARY.md` yourself.
- If a persisted or public name was left as-is, say so in the PR description so the next reader doesn't think the rename was missed.
