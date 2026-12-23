# repertoire

My skills for coding agents, built to the [Agent Skills standard](https://agentskills.io) so any agent can read them.

## What's in here

### Naming and domain modeling

A suite for keeping a codebase's language honest. Each skill does one job, and each file it keeps has exactly one skill that writes to it; the others only propose changes.

| Skill | What it does | Writes |
| :--- | :--- | :--- |
| [`kaleidonym`](skills/kaleidonym) | Names (or renames) one specific thing by reframing it with ideonomy's operators and dimension-prompts, then picks a candidate. | nothing |
| [`glossary`](skills/glossary) | Curates the project's ubiquitous language: settles contested terms and maps each to the code that carries it. | `GLOSSARY.md` |
| [`drift`](skills/drift) | Audits code, schema, and copy against the glossary, and accepted ADRs against the code, and reports where they've diverged. | nothing |
| [`rename`](skills/rename) | Carries out an agreed rename across code, schema, routes, and copy in reviewable steps. | code |
| [`domain-boundaries`](skills/domain-boundaries) | Finds where a word means different things in different places and draws the boundaries between territories. | `docs/domain/boundaries.md` |
| [`invariants`](skills/invariants) | Walks concrete cases through the model to find missing concepts and the rules that must always hold. | `docs/domain/invariants.md` |
| [`decisions`](skills/decisions) | Records decisions that are hard to reverse, look like a mistake from the code alone, and were chosen over an option someone seriously wanted, as ADRs, and nothing less. | `docs/adr/` |
| [`domain-modeling-pass`](skills/domain-modeling-pass) | Runs a round of domain modeling, the first or the fifth, and calls the others as needs come up. | nothing |

A repo can move any of these files by saying where in `docs/agents/domain.md`, one `key: path` line per moved doc (`glossary`, `boundaries`, `invariants`, `adr`, plus `issues` for drift's issue tracker); `glossary` owns that file and shows the format. A repo set up before the renames below keeps working: its `contexts:` key and `docs/domain/contexts.md` still count as the boundaries file, and `drift` mentions them once as a cheap fix.

A skill that doesn't own a file hands its change to the owner written in that file's own format (a glossary entry, an invariant line), so the proposal can be pasted in later even if the session that made it is gone.

Four of these skills were renamed in December 2026, so an installed plugin's old slash commands no longer exist (`/repertoire:model-session` is now `/repertoire:domain-modeling-pass`, and so on):

- `model-session` is now `domain-modeling-pass`
- `scenarios` is now `invariants`
- `decide` is now `decisions`
- `contexts` is now `domain-boundaries`, and the parts of the system it separates are called territories

If you installed with `npx skills add` or copied the directories, reinstall, then delete the four old directories listed above from your skills folder. A leftover copy keeps loading beside its replacement and hands off to siblings under their old names.

### Working style

Two halves of one idea from *The Adult ADHD Tool Kit*: the gap between knowing what to do and doing it. One half shapes what the reader sees. The other is aimed at the agent. When both are on, `follow-through` decides what a response says and `you-are-here` decides how it reads. They turn on differently. You start `you-are-here` yourself. `follow-through` loads when you flag unfinished work, or from the start of every session if you install its hooks. To have both on all the time, install the hooks and run `/you-are-here`.

| Skill | What it does | Writes |
| :--- | :--- | :--- |
| [`you-are-here`](skills/you-are-here) | Shapes responses for a reader with little working memory to spare: next action first, where the work stands, failures before wins. Runs only when you ask for it. | nothing |
| [`follow-through`](skills/follow-through) | Keeps the agent from handing back work, skipping the hard part, or claiming done without checking. Includes optional Claude Code hooks that cue it at the moment of action. | nothing |

Each skill is a directory with a `SKILL.md` (YAML frontmatter + instructions), optionally bundling `references/`, `scripts/`, or `assets/`.
See the [specification](https://agentskills.io/specification) for the format.

## Take what you want

Grab a single skill with [skills.sh](https://www.skills.sh), passing its name from the table above:

```bash
npx skills add phaedryx/repertoire --skill kaleidonym
```

Or install every skill at once:

```bash
npx skills add phaedryx/repertoire
```

Either way relies on the flat `skills/<name>/SKILL.md` layout the CLI expects.
You can also grab one by hand, copying (or symlinking) a skill directory into the skills path your agent reads, like Claude Code's `~/.claude/skills/`:

```bash
cp -R skills/kaleidonym ~/.claude/skills/kaleidonym
```

In Claude Code, you can install the whole suite as a plugin instead:

```
/plugin install repertoire --marketplace phaedryx/repertoire
```

On Claude Code older than 2.1.275, add the marketplace first:

```
/plugin marketplace add phaedryx/repertoire
/plugin install repertoire@repertoire
```

Plugin skills are namespaced, so they run as `/repertoire:kaleidonym`, `/repertoire:glossary`, and so on.

The suite's skills refer to each other by name and still work alone; installing them together gives the full hand-offs.

## Does it pass?

```bash
pip install skills-ref==0.1.1   # once (installs the `agentskills` CLI)
./bin/validate           # checks every skill in skills/
```

The format check allows two Claude Code frontmatter fields the standard doesn't define, `disable-model-invocation` and `user-invocable`, as long as each is `true` or `false`. Other agents ignore them. Any other unknown field still fails.

Besides the per-skill format check, `bin/validate` runs `bin/check-suite`. It fails when a skill is missing from the marketplace (its `skills` list or its description) or from this README's table. It also fails when a skill, this README, the marketplace, or the routing eval's expectations still name a skill by its old name (listed under the December 2026 renames above), since a hand-off to a name that no longer exists sends the agent looking for nothing. It also fails when the skills' "Owns" lines and the owner table in `glossary` disagree in either direction, or when two skills claim the same file. It also fails if `you-are-here` loses `disable-model-invocation: true`, since the routing eval can't notice that. Finally, it fails if `follow-through`'s `cards.sh` stops printing the cards table, which happens when the table's markers or header change. When the `claude` CLI is on the path, `bin/validate` also runs `claude plugin validate .`.

CI runs `bin/validate` on every push and pull request. CI has no `claude` CLI, so the plugin manifest check runs only locally.

Before changing a skill's `description`, run the routing eval in [`evals/routing`](evals/routing) against the current `skills/` and against the edited copy. It needs a logged-in `claude` CLI, so it isn't part of CI.

## Credits

Some of the ideas in domain-modeling were inspired by Matt Pocock's [`domain-modeling`](https://github.com/mattpocock/skills/tree/main/skills/engineering/domain-modeling) skill

## License

[MIT](LICENSE)
