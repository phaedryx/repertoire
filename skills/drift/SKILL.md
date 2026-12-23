---
name: drift
description: >-
  Read-only audit of how far a codebase has drifted from what its GLOSSARY.md and ADRs claim: avoided words still in identifiers or UI copy, glossary terms nothing in the code uses, heavily used code concepts with no glossary entry, _Code:_ mappings and bolded cross-references that point nowhere, and accepted ADRs whose decision names code that no longer exists.
  Use before a naming or modeling session, after a large feature lands, on a schedule, or whenever someone asks whether the glossary or the ADRs are still true.
  Triggers: "drift", "audit the glossary", "is the glossary stale", "are our ADRs still accurate", "glossary health", "where are we still saying", "check our terminology".
  Writes nothing; proposes fixes for `glossary`, `kaleidonym`, `rename`, `invariants`, and `decisions` to act on.
---

# Drift

Compares what the glossary says against what the code, schema, and copy actually say, and reports the gaps. It never edits anything: every finding names the skill that would fix it.

Read `docs/agents/domain.md` first if it exists; it can move the glossary away from `GLOSSARY.md` at the root, and every path below means the resolved one. The boundaries file is `docs/domain/boundaries.md`; an older repo's `docs/domain/contexts.md`, or a `contexts:` key, counts as the same file when there is no `boundaries.md` or `boundaries:` key. If there is no glossary at all, say so in one line and suggest `glossary` to scaffold one — there is nothing to drift from.

If the user names an area (a feature, a directory, a territory), limit checks 1–4, 7, and 9 to that area's code and the entries it uses, and check 8 to the ADRs that name that code; checks 5 and 6 are about the glossary as a whole and stay repo-wide.

## What to check

Run these in order; each is a separate section of the report.

1. **Avoided words in use.** For each word on an `_Avoid:_` list, `rg` it (case-insensitive, with snake, camel, and Pascal forms) across code, the current schema (`db/schema.rb`, `structure.sql`, or equivalent — not migration files, which record history), locale files, and product docs. Separate *identifiers* (costly: a rename) from *copy and comments* (cheap: an edit). Ignore matches in the glossary itself, in CHANGELOGs, and in ADRs: an ADR's wording records history. Whether an ADR's decision still holds is a separate question, and check 8 asks it.
2. **Broken references.** For each `_Code:_` identifier, confirm it still exists. A missing one usually means a rename happened without the glossary. Also check every bolded term inside a definition against the entries' `##` headings (a plural or possessive ending outside the bold is fine); a bold with no matching entry is a broken link. Report one more thing here, once: a boundaries file still at the old `docs/domain/contexts.md`, or under a `contexts:` key. Both still work, so it is a cheap fix, not a break: the key belongs to `glossary`, the file move to `domain-boundaries`.
3. **Orphan terms.** Glossary terms with no `_Code:_` and no use anywhere in code or copy. These are candidates for removal, not proof: a term can be live in conversation and absent from code.
4. **Unglossed concepts.** The most-referenced model, table, and enum names that no glossary entry claims through its term or its `_Code:_`. Rank by reference count and report the top ten at most; an exhaustive list is noise.
5. **Unsettled terms.** If the repo has an issue tracker CLI available (`gh`, or another configured in `docs/agents/domain.md`), search recent open issues for avoided words and orphan terms. A debate in an issue is evidence the glossary hasn't settled something, or settled it and nobody noticed. Also list open issues titled `Parked term: <term>`: that is where `glossary` files a term the user parked, and one left open for months is a decision nobody is making.
6. **Glossary growth.** Count entries and compare with the glossary three months ago: `git log -1 --format=%H --before="3 months ago" -- <glossary path>`, then `git show <sha>:<glossary path>`. If that finds nothing, the glossary is younger than three months; compare with its first commit instead and say so. If `git show` fails (a shallow clone, rewritten history), report the current count alone and say the history isn't available. A glossary that only ever grows is a warning sign; say whether it has ever shrunk.
7. **Enforcement claims.** If the invariants file exists, check every `enforced:` that names a mechanism (an index, a validation, a constraint) and confirm it still exists. A stale "enforced" line is worse than "nowhere yet": it reads as a guarantee. Do the same for the directories in the boundaries file's `Code:` lines.
9. **Misfiled rules.** Search each entry's definition for *must*, *should*, *when*, *always*, *never*, and *only if*. Each is a sign that the definition is carrying a rule or a behavior: a rule that must always hold belongs to `invariants`, a behavior to the issue or the spec. Read the sentence before reporting it; "the date when an **Order** ships" is still a definition. A rule left in a definition never gets an `enforced:` line, so nobody checks whether the code holds to it.
8. **Stale decisions.** If the ADR directory exists, take each ADR whose status is `accepted` (an ADR with no status line counts as accepted). For the identifiers its decision names in backticks (the opening paragraph, or a Decision section in an older format, not the rejected options), confirm each still exists. A missing one means the identifier was renamed or the code moved on from the decision; say which it looks like. Also report how many ADRs are accepted and whether any has ever been superseded, retired, or deleted. `git log --diff-filter=D --name-only --format= -- <adr dir>` lists deleted ADRs; name each one, so a gap in the numbering has an explanation. Years of ADRs with none ever retired is the same warning sign as a glossary that never shrinks.

## Report shape

```
**Glossary:** <path>, <N> entries (<M> three months ago; shrank|grew|unchanged)

**Avoided words in use**
- `bundle` — 14 identifiers in 6 files (app/models/bundle_price.rb, …), 3 copy strings; → rename
**Broken references**
- Package → `ProductPackage` not found; did it become `Package`? → glossary
- Invoice bolds **Order**, which has no entry; → glossary
**Orphan terms**
- Tier — no code, no copy; → glossary (remove or confirm)
**Unglossed concepts**
- `Jurisdiction` — 412 references; → glossary
**Unsettled terms**
- #1234 uses "plan" and "package" interchangeably; → glossary
- #1301 "Parked term: Tier" opened 2026-08-02, still open; → glossary
**Enforcement claims**
- "A package belongs to exactly one jurisdiction" says enforced by a unique index on product_packages.jurisdiction_id; no such index in db/schema.rb; → invariants
**Stale decisions** (9 accepted, 2 superseded, none retired, 1 deleted: 0005-use-uuid-keys.md)
- ADR 0004 "Prices live on BundlePrice": `BundlePrice` not found; looks renamed to `PackagePrice`, decision likely holds; → decisions
**Misfiled rules**
- Package: "must belong to exactly one **Jurisdiction**" is an invariant; → invariants

**Worst first:** <one sentence naming the finding to fix first and why>
```

Every finding ends with the skill that fixes it. Leave out empty sections rather than writing "none". Keep counts exact and paths real; a finding the reader can't verify is a finding they'll ignore.

## Ranking

Put first whatever will cost the most later: an avoided word spreading in identifiers beats one stuck in old copy, a broken reference beats an orphan, and a stale "enforced" line or a stale accepted ADR beats both, because each reads as a guarantee. Say why in the closing line, in one sentence.
