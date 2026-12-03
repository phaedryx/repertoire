#!/usr/bin/env sh
# SessionStart hook for follow-through: prints the cards table from SKILL.md
# (between the cards:begin and cards:end markers) so it's in context before
# the first edit. SKILL.md stays the only copy of the cards.
# Never blocks session start: every failure exits 0 with no output.

skill="$(dirname -- "$0")/../SKILL.md"
[ -f "$skill" ] || exit 0

cards=$(awk '
  /<!-- cards:end -->/   { on = 0 }
  on                     { print }
  /<!-- cards:begin -->/ { on = 1 }
' "$skill" 2>/dev/null) || exit 0
[ -n "$cards" ] || exit 0

printf 'follow-through is on for this session. When you catch one of these thoughts, do the action beside it:\n\n%s\n' "$cards"
exit 0
