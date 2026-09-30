#!/usr/bin/env bash
# Print the text for claude.ai's preferences box, built from the installed
# skills, so claude.ai and Claude Code follow one version of the rules.
# Claude Code gets the same text from the style-inject hook. claude.ai has no
# hooks, and the preferences box is the only text every chat is sure to see.
#
#   ./build-preferences.sh > preferences.txt      then paste it into
#   claude.ai > Settings > Profile > personal preferences
set -eu
SK="${SKILLS:-$HOME/.claude/skills}"
body() { sed '1{/^---$/!q};1,/^---$/d' "$1"; }

body "$SK/house-style/SKILL.md" | sed "1{/^$/d}"
echo
echo "# plaintalk"
echo
# The sources and the rules. The rest of the skill covers rewriting someone
# else's text, which a chat asks for explicitly.
body "$SK/plaintalk/SKILL.md" | sed -n '/^# plaintalk/,/^## Why these/p' | sed '1,2d;$d'
echo
echo "# Reasoning"
echo
echo "For substantial work (a design, an analysis, a choice between options, a"
echo "decision that is costly to reverse, or a short verdict question such as"
echo "\"is X safe\"), load the first-principled skill before proposing an approach."
echo "Skip it for mechanical edits and lookups, and when you are Claude Opus 5.5."
