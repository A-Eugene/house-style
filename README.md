# house-style

Personal reply-shape and formatting rules, as a skill.

Governs the shape of a reply: bullets over paragraphs, an example per claim,
length that tracks complexity, corrections by replacement, and every equation on
its own line in a portable LaTeX subset.

Pairs with [plaintalk](https://github.com/A-Eugene/plaintalk), which governs the
sentences inside the reply. Both are always-on. Neither replaces the other.

## Install

```bash
mkdir -p ~/.claude/skills/house-style
cp SKILL.md ~/.claude/skills/house-style/
```

On claude.ai, paste `SKILL.md` below the frontmatter into Settings → Preferences.
There is no hook surface there, so preferences is the only path that is present
before the first reply.

## Why a skill and not a CLAUDE.md block

A CLAUDE.md block is present in every session and needs no trigger, which makes
it the stronger mechanism on one machine. It is also not installable: it only
works after you hand-edit global config on each machine, and ten such blocks turn
that file into a drawer where no line can be traced to an owner.

The frontmatter description carries the highest-value rules directly, so a
session that never opens the body still applies most of them.
