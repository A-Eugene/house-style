# house-style

Personal reply-shape and formatting rules, as a skill.

Governs the shape of a reply: bullets over paragraphs, an example per claim,
length that tracks complexity, corrections by replacement, and every equation on
its own line in a portable LaTeX subset.

Pairs with [plaintalk](https://github.com/A-Eugene/plaintalk), which governs the
sentences inside the reply. Both are always-on. Neither replaces the other.

## Install

```bash
./install.sh
```

`install.sh` copies the skill into `~/.claude/skills/house-style`. That folder is
also a plugin (`house-style@skills-dir`) whose startup hook puts the whole skill
into every session, so the rules apply without the skill being called.

On claude.ai, upload the repository ZIP under Settings → Capabilities → Skills.

## claude.ai

claude.ai has no hooks, so its preferences box carries the rules as text.
`./build-preferences.sh` prints house-style, plaintalk's rules and the
first-principled trigger from the installed skills. Paste its output into
Settings > Profile > personal preferences, and run it again after either skill
changes.
