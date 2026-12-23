---
name: domain-boundaries
description: >-
  Finds where one word means different things in different parts of a system and draws the boundaries between those parts, which it calls territories (DDD's bounded contexts), recording them in docs/domain/boundaries.md with which terms each territory owns and how meanings translate across each boundary.
  Use when the same term causes confusion between teams or modules ("Customer means something else in billing"), when a glossary has entries that only hold in part of the system, or before splitting a module or service.
  Triggers: "bounded context", "context map", "means something different in", "two meanings", "which team owns this term", "split this domain".
  Not for settling a single term (use `glossary`) or naming one thing (use `kaleidonym`).
---

# Domain boundaries

Owns `docs/domain/boundaries.md` (or the path `docs/agents/domain.md` sets). Earn each boundary: draw one only where a word actually changes meaning, not wherever the code has a folder.

A territory is a part of the system inside which every term has one meaning; DDD calls it a bounded context. This suite says territory, because "context" already means too many other things.

## Step 0 — find the collision

Read `docs/agents/domain.md` first if it exists; every path in this skill means the resolved one. An older repo's `docs/domain/contexts.md`, or a `contexts:` key, counts as the boundaries file when there is no `boundaries.md` or `boundaries:` key; keep writing to it there, and offer to move it to `boundaries.md`; the `contexts:` key, if any, is `glossary`'s to change.

Start from a word, not a diagram. Take the term the user named, or the glossary's territory-prefixed entries, and find every place it is used: models, tables, services, UI copy, and the teams or docs that use it. For each place, write one sentence on what the word means *there*. If every sentence says the same thing, there is no boundary; say so and stop.

## Step 1 — draw the boundaries

Where the meanings split, name the territories after what they do (Billing, Fulfilment, Compliance), not after code folders. For each territory, record:

- **Owns:** the terms whose meaning it defines.
- **Code:** the directories, engines, or services that make it up. A territory whose code is spread everywhere is worth saying so plainly.
- **Translates:** for each neighbour it talks to, how its terms map across the boundary ("Billing's Customer is Compliance's Organization, joined on `organization_id`"), and the relationship, in parentheses after the neighbour's name.

The relationship says whose model wins at the boundary. Usually one side is upstream, the one whose changes the other has to absorb. Name it, then say how the downstream side copes, as `(Compliance upstream; Billing translates)`:

- **conforms:** uses the upstream's terms as they are. Cheap, but the upstream's model leaks in.
- **translates:** maps them at the boundary, in one place (an anticorruption layer). Worth it when the downstream side is where the business's important rules live.

Sometimes neither side wins:

- **shares:** both sides edit the same piece of code and must agree on every change (a shared kernel). It takes no upstream: write `(Billing and Compliance share)`. Keep that piece small.

Use only these three words, so the lines stay greppable. If neither side is upstream and they share no code, write `no upstream` and say why in one line; two territories that change in lockstep are often one territory.

## The file

```markdown
# Domain boundaries

## Billing
Owns: Customer, Invoice, Plan
Code: app/models/billing/, app/services/billing/
Translates:
- to Compliance (Compliance upstream; Billing translates): Customer → Organization (organization_id); Plan has no equivalent

## Compliance
Owns: Organization, Jurisdiction, Package
Code: app/models/, packs/compliance/
Translates:
- to Billing (Compliance upstream; Billing translates): Package → Plan line item (product_packages.billing_sku)
```

Keep one section per territory and one line per translation. A boundaries file that needs prose to explain it is drawing too many boundaries.

## Step 2 — hand off

- Propose territory-prefixed glossary entries (`Billing: Customer`) for `glossary` to apply, written as full entries in the glossary's format, with a cross-reference to another territory's term bolded under its prefixed heading (`**Compliance: Organization**`); don't edit the glossary here.
- When a word is so overloaded that prefixing isn't enough, suggest `kaleidonym` for one side.
- If drawing a boundary is a hard-to-reverse choice (a service split, a schema split), suggest recording it with `decisions`.

Propose the change to the boundaries file as a diff and write it only after the user agrees.
