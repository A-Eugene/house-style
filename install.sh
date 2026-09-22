#!/usr/bin/env bash
# Claude Code: copy the skill into ~/.claude/skills. Copies, never symlinks.
set -eu; cd "$(dirname "$0")"
mkdir -p ~/.claude/skills/house-style && cp SKILL.md ~/.claude/skills/house-style/SKILL.md
echo "installed: ~/.claude/skills/house-style/SKILL.md"
echo "claude.ai: paste SKILL.md below the frontmatter into Settings > Preferences"
