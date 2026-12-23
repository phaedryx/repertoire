---
name: domain-modeling-pass
description: >-
  Runs an interactive domain-modeling session: interviews the user about a feature or area one question at a time, and calls the sibling skills as needs come up — glossary for contested terms, kaleidonym for missing names, invariants to test the model, domain-boundaries for words that change meaning, decisions for hard choices, drift to start from the current state.
  Use when starting design on a feature that touches core concepts, onboarding a codebase's domain, or when the user asks to "grill" them about a model.
  Triggers: "modeling session", "another round of domain modeling", "domain modeling pass", "model this domain", "grill me", "walk me through the domain", "let's design the model for".
  It writes no domain docs of its own; for one specific task, call that sibling skill directly.
---

# Domain modeling pass

A conductor, not a soloist. It decides which sibling skill the conversation needs next and follows that skill's procedure; it never writes domain docs itself.

To hand off, invoke the sibling with your Skill tool under whatever name it's installed as: `repertoire:<name>` from the plugin, plain `<name>` from the `skills` CLI or a copy. A sibling is missing only if neither name is available. Follow it for the one item that came up. When that item is settled, or the user parks it, come back here and ask the next question; don't carry on with the sibling's whole procedure.

| Need | Skill |
|---|---|
| Where things stand before starting | `drift` |
| A term is vague or contested | `glossary` |
| A concept is clear but has no good name | `kaleidonym` |
| "Does the model handle…?" | `invariants` |
| A word means different things in different places | `domain-boundaries` |
| A hard-to-reverse choice was just made | `decisions` |
| A rename was agreed | `rename` (usually after the session, not during) |

If a sibling isn't installed, do its thinking inline but not its writing: show what it would add, in the target file's own format, and say once that installing the sibling would let it write the file. Only a doc's owner writes it.

## How to run it

1. **Set the scope.** One sentence on what the session covers, agreed with the user. A session about "the domain" never ends.
2. **Read before asking.** Read `docs/agents/domain.md` if it exists to find where the domain docs live, then the glossary, the boundaries file (an older repo's `docs/domain/contexts.md`, or a `contexts:` key, counts as it when there is no `boundaries.md` or `boundaries:` key), and invariants if they exist, and the code for the area. Optionally run `drift` scoped to the area. Ask nothing the files answer.
3. **Ask one question at a time.** Each question is concrete and closes one thing. Prefer "if Acme adds Texas mid-year, is that a new package or the same one?" over "how do packages work?"
4. **Hand off as needs appear.** When an answer exposes a contested term, a missing name, a rule, or a decision, switch to that skill for that one item, then come back.
5. **Record as you go.** Each sibling proposes its own write and waits for agreement; each write lands as soon as the user agrees, before the next question, so the rest of the session is checked against it.
6. **Stop when the scope is covered,** or after about twenty questions, whichever comes first, and say what's still open.

## Closing summary

End with a short list, nothing else:

```
**Recorded:** 3 glossary entries, 2 invariants, ADR 0008
**Open:** whether a package can span jurisdictions (needs product)
**Next:** `rename` Bundle → Package once ADR 0008 is accepted
```

Every parked item goes on **Open:** with who can answer it. A parked term also gets `glossary`'s offer to file it as an issue, so it outlives the session.
