---
name: contexts
description: >-
  Finds where one word means different things in different parts of a system and draws the boundaries between those parts (bounded contexts), recording them in docs/domain/contexts.md with which terms each context owns and how meanings translate across each boundary.
  Use when the same term causes confusion between teams or modules ("Customer means something else in billing"), when a glossary has entries that only hold in part of the system, or before splitting a module or service.
  Triggers: "bounded context", "context map", "means something different in", "two meanings", "which team owns this term", "split this domain".
  Not for settling a single term (use `glossary`) or naming one thing (use `kaleidonym`).
---

# Contexts

Owns `docs/domain/contexts.md` (or the path `docs/agents/domain.md` sets). Earn each boundary: draw one only where a word actually changes meaning, not wherever the code has a folder.

## Step 0 — find the collision

Read `docs/agents/domain.md` first if it exists; every path in this skill means the resolved one.

Start from a word, not a diagram. Take the term the user named, or the glossary's context-prefixed entries, and find every place it is used: models, tables, services, UI copy, and the teams or docs that use it. For each place, write one sentence on what the word means *there*. If every sentence says the same thing, there is no boundary; say so and stop.

## Step 1 — draw the boundaries

Where the meanings split, name the contexts after what they do (Billing, Fulfilment, Compliance), not after code folders. For each context, record:

- **Owns:** the terms whose meaning it defines.
- **Code:** the directories, engines, or services that make it up. A context whose code is spread everywhere is worth saying so plainly.
- **Translates:** for each neighbour it talks to, how its terms map across the boundary ("Billing's Customer is Compliance's Organization, joined on `organization_id`").

## The file

```markdown
# Contexts

## Billing
Owns: Customer, Invoice, Plan
Code: app/models/billing/, app/services/billing/
Translates:
- to Compliance: Customer → Organization (organization_id); Plan has no equivalent

## Compliance
Owns: Organization, Jurisdiction, Package
Code: app/models/, packs/compliance/
Translates:
- to Billing: Package → Plan line item (product_packages.billing_sku)
```

Keep one section per context and one line per translation. A context map that needs prose to explain it is drawing too many boundaries.

## Step 2 — hand off

- Propose context-prefixed glossary entries (`Billing: Customer`) for `glossary` to apply, written as full entries in the glossary's format; don't edit the glossary here.
- When a word is so overloaded that prefixing isn't enough, suggest `kaleidonym` for one side.
- If drawing a boundary is a hard-to-reverse choice (a service split, a schema split), suggest recording it with `decide`.

Propose the change to the contexts file as a diff and write it only after the user agrees.
