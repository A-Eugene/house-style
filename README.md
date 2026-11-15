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

`install.sh` copies the skill into `~/.claude/skills/house-style`. Then add the
load block from "Where it works" to your global instructions.

`./install.sh --hooks` also installs `hooks/retroactive-guard.sh` and registers it
in `~/.claude/settings.json`. It warns when text written into a file narrates a
change instead of stating what is true now, which is rule 4.

`install.sh` also registers `update.sh` as a SessionStart hook. At each session start it checks GitHub, and when `main` has moved past the installed commit it reinstalls in the background with the same command. The new version loads in the next session. An install from uncommitted or unpushed changes is left alone.

On claude.ai, zip a folder named `house-style` that holds `SKILL.md`, and upload it
under Settings › Customize › Skills.

## claude.ai

The load block is the usual way to apply the rules on claude.ai. To keep the
rules in context without any loading, `./build-preferences.sh` prints
house-style, plaintalk's rules and the first-principled trigger from the
installed skills instead. Paste its output into
Settings > Profile > personal preferences, and run it again after either skill
changes.

## Where it works

A skill's body reaches a session only when the model loads it, so the skill
needs one instruction that is always present. Put this block in your global
instructions: `~/.claude/CLAUDE.md` for Claude Code, Settings › Instructions for
Claude on claude.ai. Keep the lines for the skills you install.

```
## Skills to load
At the start of every turn, if a skill below is not already loaded in this conversation, load it before writing anything, including in resumed conversations and on tasks unrelated to writing.
- plaintalk and house-style: every turn.
- first-principled: only for substantial work (a design, an analysis, a choice between options, a costly decision, a verdict question).
```

Tested on Claude Code on 2026-10-01: in resumed conversations it loaded
plaintalk and house-style on every turn, and first-principled on a design
question on Claude Opus 5.

| Surface | Install | What applies it |
|---|---|---|
| Claude Code | `./install.sh` | The block above in `~/.claude/CLAUDE.md` |
| claude.ai chat and Cowork | Upload a zip of a folder named `house-style` that holds `SKILL.md`, under Settings › Customize › Skills | The block above in Instructions for Claude |
| Codex | `./install.sh --codex` writes a marked block into `~/.codex/AGENTS.md` | Always in context |
| Gemini CLI | `gemini extensions install https://github.com/A-Eugene/house-style` | Always in context (context file `SKILL.md`), untested |
