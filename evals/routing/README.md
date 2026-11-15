# Routing eval

Checks which sibling skill Claude reaches for first, for queries where the suite's skills could plausibly compete: an agreed rename versus a name still being chosen, "what do we call" for an existing term versus a new one, a domain edge case versus a debugging question, and so on.

```bash
evals/routing/run                              # 49 queries × 3 reps
evals/routing/run --only h-stale-docs --reps 9 # one query, more samples
evals/routing/run --skills /path/to/candidate  # measure an edited copy
```

It needs a logged-in `claude` CLI and makes one model call per query per rep, so it runs by hand, not in CI. Run it before keeping any change to a skill's `description`, against the current `skills/` and then against the edited copy.

- `queries.json` holds each query and the skills that count as right. `none` accepts any skill outside the suite, or no skill at all.
- `fixture/` is a small made-up Rails app. Each run copies it into a fresh git repo. Without a repo to look at, the model explores until it runs out of turns and never picks a skill, so an empty directory reports false misses.

## What it can and can't tell you

Baseline (2026-11-15, current descriptions): 142 of 147 runs routed as expected. Every phrasing a multi-model review predicted would collide routed correctly. The two rows that miss are under-triggering on terse phrasing, not collisions:

- `h-edgecase-domain`: the model works through the edge case itself instead of loading `scenarios`.
- `h-whatcall-existing-short`: picks `glossary` about half the time and otherwise answers directly.

They are the place to start if you tune the `scenarios` or `glossary` descriptions.

It is better at catching a skill that fires when it shouldn't than one that stops firing. The skill names carry most of the routing. Cutting `decide`'s description to one line still routed 17 of 18 of its runs.

A personal copy of a suite skill in `~/.claude/skills` competes with the plugin copy. Move it aside before a run; the runner warns when it finds one.
