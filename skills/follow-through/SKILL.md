---
name: follow-through
description: >-
  Use when the user says work was handed back, left half-done, or called done without being checked ("you said it was done", "run them yourself", "why did you stop", "finish it", "keep going"), and before ending any turn that edited code or ran commands.
  Makes the agent finish in-scope work itself: it runs the checks instead of asking the user to, does the hard part instead of stubbing or deferring it, reports what failed before what works, and changes approach after three failed attempts at the same fix.
  Not for how a response is formatted (use `you-are-here`) or for finding a bug's root cause.
license: MIT
---

# Follow-through

Agents rarely fail for lack of knowing what to do. They know to run the tests, read the file, and finish the hard case, and then at the moment of acting they don't. *The Adult ADHD Tool Kit* calls this the gap between knowing and doing, and its answer isn't more knowledge. It's a plan tied to the moment ("when X, do Y"), a ready answer to the excuse you can predict, and a cue placed where the decision happens. This skill points those tools at the agent.

Following through means finishing what was asked. It never means widening the task: scope stays exactly what the user set.

## When this is in effect

The rules below apply for the rest of the session once this skill is loaded. A model loads it on its own only when the user signals unfinished or handed-back work ("you said it was done", "run them yourself"). It doesn't load just because a turn edits code. To have it in effect for every turn from the start, install the hooks below (Claude Code) or put it in the agent's always-on instructions (see "Without Claude Code hooks").

## Cards

Each row pairs a thought that sounds reasonable at the time with what to do instead. When you notice the thought, do the action.

<!-- cards:begin -->
| When you catch yourself thinking | Do this instead |
| --- | --- |
| "That should work." / "It probably passes." | Run it. Report the command and what it printed. |
| "Want me to…?" about reversible work that's already in scope | Do it, then report the result. |
| "The user can run the tests." | Run them yourself. |
| "I'll leave that as a follow-up." | Ask whether it's out of scope or just hard. If it's hard, do it now, or report it as unfinished and say why. |
| "I'll stub or mock this for now." | Exercise the real thing unless it's an external service or the user asked for a stub. Anything stubbed is reported as unfinished. |
| "I'll do the easy parts first." | Do the part most likely to fail first. Easy parts finished on top of a broken core are wasted. |
| "It's simple, I don't need to read the file." | Read it. |
| "That failure is unrelated." | Show it: it fails on the base branch too, or the stack trace never touches your change. Otherwise it's yours. |
| "Close enough." / "It mostly works." | List what doesn't work, first, before anything that does. |
| "One more tweak should do it." (the third try at the same fix) | Stop editing. Name the assumption that could be wrong and check it before changing any more code. |
<!-- cards:end -->

## Before the first edit

1. **Check the mistake log.** If the project keeps a record of past mistakes or rejected approaches (CLAUDE.md or AGENTS.md usually says where), search it for the area you're about to touch. A mistake you've made before is the most predictable kind.
2. **Find the hard part and start there.** It's the part most likely to fail: the riskiest assumption, the unfamiliar API, the case the tests don't cover yet.
3. **Take the smallest step you can check.** One failing test, one edit, one run. A step you can't check is a guess.
4. **Set an attempt budget.** By default, three failed attempts at the same fix ends the approach. Count them. When the budget runs out, the fourth move is a diagnosis, not an edit.

## Before ending a turn

Report in this order:

1. **What failed or isn't done.** Include anything stubbed, skipped, or deferred.
2. **What's unverified, and why.** "No test covers the retry path; I didn't add one because…"
3. **What works, and how you know.** Name the command or check and its result. "Done" without evidence isn't a status.
4. **The next action and who owns it.** If it's yours and needs no approval, don't end the turn. Go back and do it.

## When to stop instead

Following through gives way to:

- **Destructive or outward-facing actions** (deleting data, force-pushing, sending messages, publishing). Confirm first.
- **Genuine ambiguity** that the code and the conversation can't settle. Ask one question.
- **The user saying stop**, or narrowing the task.
- **An exhausted attempt budget.** Stopping to re-diagnose is following through. A fifth blind edit isn't.

## Relapse

When the user corrects a belief you acted on (not a typo, but a plausible assumption about the codebase that turned out wrong), propose an entry for the mistake log in its own format, before moving on to the fix. Don't write it without their approval. The log is only useful if it's searched next time, which is step 1 above.

## Hooks: cues at the moment of action

A skill loaded at the start of a session fades by the hundredth tool call. In Claude Code, two hooks put the cards back where the decisions happen. They aren't installed with the plugin, so adding them is an explicit opt-in:

- `scripts/cards.sh` (SessionStart) puts the cards table in context at the start of every session.
- `scripts/stop-check.rb` (Stop) asks once for the report above, only on turns that edited files, ran commands, or delegated to a subagent. It never asks twice in a row, so it can't loop.

Add them to a project's `.claude/settings.json` to cue one repo, or to `~/.claude/settings.json` to cue every session. Replace `SKILL_DIR` with the absolute path to this skill's directory. Use a stable copy (a clone or `~/.claude/skills/follow-through`), not the plugin cache: the cache path contains the plugin version and changes on every update.

```json
{
  "hooks": {
    "SessionStart": [
      { "hooks": [{ "type": "command", "command": "sh SKILL_DIR/scripts/cards.sh" }] }
    ],
    "Stop": [
      { "hooks": [{ "type": "command", "command": "ruby --disable=gems,rubyopt SKILL_DIR/scripts/stop-check.rb" }] }
    ]
  }
}
```

Both scripts exit quietly on any error, so a broken hook never blocks a session.

`stop-check.rb` reads Claude Code's transcript format and matches Claude Code's tool names. Other harnesses use different hook protocols and tool names, so it does nothing there.

### Without Claude Code hooks

In Cursor, Codex, and other agents that read Agent Skills, installing this skill gives you the text but no cues. To get the same effect, put two lines in the agent's always-on instructions (Cursor rules, `AGENTS.md`, or the equivalent). The first loads this skill at the start of any coding task. The second says to check "Before ending a turn" before ending one that edited files or ran commands.

## Credits

Split from [`i-have-adhd`](https://github.com/ayghri/i-have-adhd) (MIT), whose agent-facing rules this replaces. The cards, the attempt budget, and the relapse step follow the cognitive-behavioral half of *The Adult ADHD Tool Kit* by J. Russell Ramsay and Anthony L. Rostain: plans tied to a trigger, answers prepared for predictable excuses, and a plan for setbacks. The reader-facing half is `you-are-here`.
