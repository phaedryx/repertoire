# repertoire

My skills for coding agents, built to the [Agent Skills standard](https://agentskills.io) so any agent can read them.

## What's in here

### Naming and domain modeling

A suite for keeping a codebase's language honest. Each skill does one job, and each file it keeps has exactly one skill that writes to it; the others only propose changes.

| Skill | What it does | Writes |
| :--- | :--- | :--- |
| [`kaleidonym`](skills/kaleidonym) | Names (or renames) one specific thing by reframing it with ideonomy's operators and dimension-prompts, then picks a candidate. | nothing |
| [`glossary`](skills/glossary) | Curates the project's ubiquitous language: settles contested terms and maps each to the code that carries it. | `GLOSSARY.md` |
| [`drift`](skills/drift) | Audits code, schema, and copy against the glossary and reports where they've diverged. | nothing |
| [`rename`](skills/rename) | Carries out an agreed rename across code, schema, routes, and copy in reviewable steps. | code |
| [`contexts`](skills/contexts) | Finds where a word means different things in different places and draws the boundaries. | `docs/domain/contexts.md` |
| [`scenarios`](skills/scenarios) | Walks concrete cases through the model to find missing concepts and the rules that must always hold. | `docs/domain/invariants.md` |
| [`decide`](skills/decide) | Records hard-to-reverse, surprising, traded-off decisions as ADRs, and nothing less. | `docs/adr/` |
| [`model-session`](skills/model-session) | Runs an interactive modeling session and calls the others as needs come up. | nothing |

A repo can move any of these files by saying where in `docs/agents/domain.md`.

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
pip install skills-ref   # once (installs the `agentskills` CLI)
./bin/validate           # checks every skill in skills/
```

CI runs the same check on every push and pull request.

## License

[MIT](LICENSE)
