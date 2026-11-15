---
name: drift
description: >-
  Read-only audit of how far a codebase's language has drifted from its GLOSSARY.md: avoided words still in identifiers or UI copy, glossary terms nothing in the code uses, heavily used code concepts with no glossary entry, and _Code:_ mappings that point at identifiers that no longer exist.
  Use before a naming or modeling session, after a large feature lands, on a schedule, or whenever someone asks whether the glossary is still true.
  Triggers: "drift", "audit the glossary", "is the glossary stale", "glossary health", "where are we still saying", "check our terminology".
  Writes nothing; proposes fixes for `glossary`, `kaleidonym`, and `rename` to act on.
---

# Drift

Compares what the glossary says against what the code, schema, and copy actually say, and reports the gaps. It never edits anything: every finding names the skill that would fix it.

Read `docs/agents/domain.md` first if it exists; it can move the glossary away from `GLOSSARY.md` at the root. If there is no glossary at all, say so in one line and suggest `glossary` to scaffold one — there is nothing to drift from.

## What to check

Run these in order; each is a separate section of the report.

1. **Avoided words in use.** For each word on an `_Avoid:_` list, `rg` it (case-insensitive, with snake, camel, and Pascal forms) across code, schema, migrations' current state, locale files, and product docs. Separate *identifiers* (costly: a rename) from *copy and comments* (cheap: an edit). Ignore matches in the glossary itself, in CHANGELOGs, and in ADRs, which record history.
2. **Broken mappings.** For each `_Code:_` identifier, confirm it still exists. A missing one usually means a rename happened without the glossary.
3. **Orphan terms.** Glossary terms with no `_Code:_` and no use anywhere in code or copy. These are candidates for removal, not proof: a term can be live in conversation and absent from code.
4. **Unglossed concepts.** The most-referenced model, table, and enum names that no glossary entry claims through its term or its `_Code:_`. Rank by reference count and report the top ten at most; an exhaustive list is noise.
5. **Disputed words.** If the repo has an issue tracker CLI available (`gh`, or another configured in `docs/agents/domain.md`), search recent open issues for avoided words and orphan terms. A debate in an issue is evidence the glossary hasn't settled something, or settled it and nobody noticed.
6. **Size.** Count entries and compare with the glossary's size in git history three months ago (`git log`, then `git show <sha>:GLOSSARY.md`). A glossary that only ever grows is a warning sign; say whether it has ever shrunk.

## Report shape

```
**Glossary:** <path>, <N> entries (<M> three months ago; shrank|grew|unchanged)

**Avoided words in use**
- `bundle` — 14 identifiers in 6 files (app/models/bundle_price.rb, …), 3 copy strings; → rename
**Broken mappings**
- Package → `ProductPackage` not found; did it become `Package`? → glossary
**Orphan terms**
- Tier — no code, no copy; → glossary (remove or confirm)
**Unglossed concepts**
- `Jurisdiction` — 412 references; → glossary
**Disputed in issues**
- #1234 uses "plan" and "package" interchangeably; → glossary

**Worst first:** <one sentence naming the finding to fix first and why>
```

Every finding ends with the skill that fixes it. Leave out empty sections rather than writing "none". Keep counts exact and paths real; a finding the reader can't verify is a finding they'll ignore.

## Ranking

Put first whatever will cost the most later: an avoided word spreading in identifiers beats one stuck in old copy, and a broken mapping beats an orphan. Say why in the closing line, in one sentence.
