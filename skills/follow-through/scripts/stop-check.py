#!/usr/bin/env python3
"""Stop hook for follow-through.

When the turn that's ending edited files or ran commands, block the stop once
and ask for follow-through's report. Turns that only talked are left alone, and
a stop that this hook already blocked (stop_hook_active) is never blocked again,
so it can't loop. Any error exits 0 with no output: a broken hook must not trap
a session.
"""
import json
import sys

# Claude Code's tool names, as they appear in transcript tool_use blocks. When
# Claude Code renames or adds a tool that edits files or runs commands, add it
# here. Agent (Task in older versions) is in the set because a turn that hands
# its edits to a subagent records Agent in this transcript, not Edit.
ACTING_TOOLS = {"Edit", "Write", "MultiEdit", "NotebookEdit", "Bash", "Agent", "Task"}

REASON = """Before ending this turn, check your reply against follow-through:
1. What failed or isn't done (including anything stubbed or deferred)? Say it first.
2. What's unverified, and why?
3. What works, and which command or check showed it?
4. Is the next action yours, with no approval needed? Then do it now instead of handing it back.
If your reply already covers all four, end the turn without repeating it."""


def is_prompt(entry):
    """True for a user's typed prompt, false for tool results and injected meta entries."""
    if entry.get("type") != "user" or entry.get("isMeta"):
        return False
    content = (entry.get("message") or {}).get("content")
    if isinstance(content, str):
        return True
    if isinstance(content, list):
        return not any(isinstance(b, dict) and b.get("type") == "tool_result" for b in content)
    return False


def tools_used_this_turn(transcript_path):
    used = set()
    with open(transcript_path, encoding="utf-8") as f:
        for line in f:
            try:
                entry = json.loads(line)
            except ValueError:
                continue
            if is_prompt(entry):
                used.clear()
            elif entry.get("type") == "assistant":
                content = (entry.get("message") or {}).get("content")
                if isinstance(content, list):
                    for block in content:
                        if isinstance(block, dict) and block.get("type") == "tool_use":
                            used.add(block.get("name"))
    return used


def main():
    data = json.load(sys.stdin)
    if data.get("stop_hook_active"):
        return
    path = data.get("transcript_path")
    if not path:
        return
    if tools_used_this_turn(path) & ACTING_TOOLS:
        print(json.dumps({"decision": "block", "reason": REASON}))


if __name__ == "__main__":
    try:
        main()
    except Exception:
        pass
    sys.exit(0)
