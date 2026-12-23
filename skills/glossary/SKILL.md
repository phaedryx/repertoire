---
name: glossary
description: >-
  Curates a project's ubiquitous language in GLOSSARY.md: challenges vague or conflicting terms, settles which word the team uses for a concept, records it with the code identifiers it maps to, and retires entries that went stale.
  Use when a term is contested or fuzzy ("is a package the same as a bundle?", "what do we call this?"), when scaffolding a glossary for an existing repo, or when trimming a bloated one.
  Triggers: "glossary", "ubiquitous language", "what do we call", "is X the same as Y", "define this term", "we keep saying three different words for".
  Not for inventing a new name for one thing (use `kaleidonym`), auditing code against the glossary (use `drift`), or carrying out a rename (use `rename`).
---

# Glossary

Owns `GLOSSARY.md` and `docs/agents/domain.md`. It is the only skill in the suite that writes to either; the others propose entries and this skill decides.

## Where the domain docs live

Default paths, overridable in `docs/agents/domain.md`. Read that file first if it exists; every path in this skill, and in its siblings, means the resolved one. The boundaries file was once `docs/domain/contexts.md` under a `contexts:` key; when a repo still has that and no `boundaries.md` or `boundaries:` key, the old file counts as the boundaries file.

| File | Owner |
|---|---|
| `GLOSSARY.md` | `glossary` |
| `docs/domain/boundaries.md` | `domain-boundaries` |
| `docs/domain/invariants.md` | `invariants` |
| `docs/adr/` | `decisions` |
| `docs/agents/domain.md` | `glossary` |

`docs/agents/domain.md` is optional; a repo that keeps the defaults doesn't need it. This skill writes it only when the user wants a doc somewhere else. One `key: path` line per doc that moves, plus the issue tracker `drift` should search if it isn't `gh`:

```markdown
# Domain docs
glossary: docs/GLOSSARY.md
boundaries: docs/architecture/boundaries.md
invariants: docs/architecture/invariants.md
adr: docs/decisions/
issues: linear
```

## The entry format

```markdown
## Package
A set of **Product**s sold together at one price tier, chosen per **Jurisdiction**.
_Code:_ `ProductPackage`, table `product_packages`
_Avoid:_ bundle (marketing's word, means a discount), plan (already the billing plan)
```

- **Definition:** one or two sentences: the kind of thing it is, then what sets it apart from others of that kind. Not how it is built, not the spec, not open questions.
- **Relationships:** when a definition uses another glossary term, bold it, spelled exactly as that entry's `##` heading reads (`**Billing: Customer**` for a territory-prefixed entry; a plural or possessive ending outside the bold is fine), and join the two with a verb that says how they relate: an **Invoice** is sent *for* an **Order**, a **Package** is chosen *per* **Jurisdiction**. "Related to" and "see also" say nothing. Bold only terms that have an entry; a bold with no entry is a broken link, and `drift` reports it.
- **`_Code:_`:** the identifiers that carry the term in code — class, table, enum, route. This is what lets `drift` and `rename` check the glossary against reality. Omit it for a concept with no code yet.
- **`_Avoid:_`:** synonyms people actually use and shouldn't, each with a reason in a few words. A word nobody uses doesn't belong here.

Entries are sorted alphabetically by term. A term that means different things in different parts of the system gets one entry per meaning, each prefixed with its territory (`Billing: Customer`) and sorted under the term, so the meanings sit together. Use only territory names that the boundaries file already has; if the boundary isn't drawn yet, write one unprefixed entry, say it has more than one meaning, and suggest `domain-boundaries`.

One file with prefixed entries works for a handful of territories. When most entries need a prefix, or each territory belongs to a different team in a separate package, the file stops reading as one language. The suite has no glossary-per-territory layout, so say that plainly instead of splitting the file on your own.

## Settling a term

1. **Read before asking.** Read the glossary at its resolved path, then the code the term lives in. A question the code already answers is a wasted question.
2. **Challenge one term at a time.** For a contested term, ask: what does it refer to, what does it not refer to, and which words are people using for it today? Test the answer against a concrete case ("so a package sold in two states is one package or two?").
3. **Stop at precision, not at a name.** If the concept is clear but no word fits, hand it to `kaleidonym` rather than inventing one here.
4. **Propose the diff, then write.** Show the entry as it will land and write it only after the user agrees. Write it as soon as the user agrees, before the next question, so the rest of the session is checked against it.
5. **Park the question, not an answer.** If the user can't settle a term yet, write nothing here; the glossary holds settled terms only. Say the open question in one line and who could answer it, and offer to file it as an issue titled `Parked term: <term>` in the tracker `drift` searches (`gh` unless `docs/agents/domain.md` names another). `drift` lists those issues, so a parked term isn't forgotten.

## Proposals from siblings

`kaleidonym`, `rename`, `domain-boundaries`, and `drift` don't write here; they hand over proposed entries already in the format above, ready to paste. Treat one as a draft, not a decision: check it against this skill's bar (a real synonym on `_Avoid:_`, `_Code:_` identifiers that exist), then show it and write it on agreement like any other entry. Because the proposal is in the file's own format, it survives the session that made it: the user can paste it here later.

## What does not go in

The most common failure is the glossary turning into a spec: an entry that says *must*, *should* or *when* is carrying a rule or a behavior. Refuse, and say where it belongs instead:

| Belongs elsewhere | Where |
|---|---|
| A decision and its trade-offs | `decisions` → `docs/adr/` |
| A rule that must always hold | `invariants` → `docs/domain/invariants.md` |
| Behavior, flows, acceptance criteria | the issue or the spec |
| Implementation notes | code comments |

## Keep it short

A healthy glossary sometimes gets shorter. When an entry has no `_Code:_` and nobody has used the term in a while, or two entries turn out to be one concept, propose removing or merging. An unreviewed glossary written by an agent is worse than none, so never append without the user seeing the entry first.

## Scaffolding an existing repo

Don't try to define everything. Pull the twenty or so nouns that appear most in models, tables, and UI copy, ask which ones people actually argue about, and write entries only for those. Everything else can wait until it causes confusion.
