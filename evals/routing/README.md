# Routing eval

Checks which sibling skill Claude reaches for first, for queries where the suite's skills could plausibly compete: an agreed rename versus a name still being chosen, "what do we call" for an existing term versus a new one, a domain edge case versus a debugging question, and so on.

```bash
evals/routing/run                              # 58 queries × 3 reps
evals/routing/run --only h-stale-docs --reps 9 # one query, more samples
evals/routing/run --skills /path/to/candidate  # measure an edited copy
evals/routing/run --distractors                # also load outside skills that compete
```

It needs a logged-in `claude` CLI and makes one model call per query per rep, so it runs by hand, not in CI. Run it before keeping any change to a skill's `description`, against the current `skills/` and then against the edited copy.

- `queries.json` holds each query and the skills that count as right. Matching is exact: `none` means no skill was called, and an outside skill counts only when it's listed by name (`other:plan-story`). So a personal skill that grabs a suite query shows up as a miss, not a pass.
- `distractors/` holds outside skills that compete with the suite for the same phrases. `--distractors` loads them as a second plugin named `outside`, so a pick shows up as `other:outside:<name>` and counts as a miss unless a query lists it. Each one is a stub: the frontmatter copied verbatim from its source, with the body left out. That is a faithful routing test, because the model picks a skill from its name and description, and the body only loads after the pick. It's off by default, so baselines with and without it stay separate.
- `fixture/` is a small made-up Rails app. Each run copies it into a fresh git repo. Without a repo to look at, the model explores until it runs out of turns and never picks a skill, so an empty directory reports false misses.

## What it can and can't tell you

Baseline (2026-12-02, exact-match scoring, current descriptions): 141 of 147 runs routed as expected. The earlier 142/147 (2026-11-15) counted any outside skill as `none`, so the two numbers aren't directly comparable. Every phrasing a multi-model review predicted would collide routed correctly. None of the misses is a collision between siblings:

- `h-whatcall-existing-short` (0/3; about half on 2026-11-15): the model answers directly instead of loading `glossary`.
- `h-edgecase-domain` (1/3): the model works through the edge case itself instead of loading `scenarios`.
- `h-stale-docs` (2/3): one run loaded a personal `document-it` skill. Under the old scoring that counted as a pass; under exact matching it's a miss. It depends on the skills installed on the machine running the eval, not on the suite.

The first two are the place to start if you tune the `invariants` (formerly `scenarios`) or `glossary` descriptions.

Baseline with `you-are-here` and `follow-through` (2026-12-03, 55 queries): 152 of 165. Nine misses came from a personal `kaleidonym` copy that was left in `~/.claude/skills`, so they don't count against the suite. The other four are `h-whatcall-existing-short` (2/3) and `h-edgecase-domain` (0/3), the two known misses above. Neither new skill pulled any of the original queries, and `follow-through`'s "should not load" queries routed to nothing. That run also had two `you-are-here` queries, since removed: `you-are-here` sets `disable-model-invocation`, so the model never sees it, and those queries routed to nothing even with the flag deleted. The routing eval can't test it; `bin/check-suite` checks that the flag is still set instead. `follow-through`'s first description, which opened with a summary of what the skill does, loaded on 0 of its 6 runs. Opening with the situations that should load it ("you said it was done", "run them yourself") brought that to 6 of 6. It's the one change in this suite where the description, not the name, decided the routing.

Distractor run (2026-12-21, a `domain-driven-design` stub whose description triggers on "ubiquitous language", "bounded context" and "context map"): the 12 queries where it could compete with `glossary` or `contexts` routed 35 of 36. The miss was `glossary-same-as` answering directly once (`none`), not the distractor; the suite's names won every overlapping phrase. The control, `ddd-aggregate`, went to the distractor 3 of 3 with it loaded and to nothing without it, which shows the distractor was really in the listing and not failing to load.

After `drift`'s description took on ADRs (2026-12-21, 55 queries): 153 of 165. The two new ADR queries routed 3/3 each: `h-adr-stale` to `drift` (0/3 on the old description, which routed it to nothing) and `h-adr-replaced` to `decide` (2/3 before). The other drift and decide queries held. Six misses came from a personal `follow-through` copy left in `~/.claude/skills` (`ft-handback`, `ft-claimed-done`); the other six are the two known misses.

After `decide`'s description took the body's test labels (2026-12-21, its 8 queries, suite copies moved aside): 24 of 24, against 23 of 24 before; the one change was `h-adr-replaced` going from 2/3 to 3/3.

After the renames (2026-12-23, 58 queries, suite copies moved aside; `model-session` → `domain-modeling-pass`, `scenarios` → `invariants`, `decide` → `decisions`, `contexts` → `domain-boundaries`): 168 of 174, against 167 of 174 on `main` just before. Every query that routed to an old name routed 3/3 to its new one, `ddd-context-map` and `ddd-bounded-context` included, so dropping "context" from the name cost nothing while the description keeps "bounded context" and "context map". The misses are the same two as before: `h-whatcall-existing-short` and `h-edgecase-domain`, both 0/3.

It is better at catching a skill that fires when it shouldn't than one that stops firing. The skill names carry most of the routing. Cutting `decide`'s description to one line still routed 17 of 18 of its runs.

A personal copy of a suite skill in `~/.claude/skills` competes with the plugin copy. Move it aside before a run; the runner warns when it finds one.
