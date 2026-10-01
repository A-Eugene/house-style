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

## Where it works

| Surface | How | Always on? |
|---|---|---|
| Claude Code, this machine | `./install.sh` (the folder loads as `house-style@skills-dir`) | Yes, through the plugin's startup hook |
| Claude Code, any machine | `claude plugin marketplace add A-Eugene/house-style` then `claude plugin install house-style@house-style` | Yes |
| claude.ai account | Customize › Plugins › Add › Add marketplace › `A-Eugene/house-style` | Cowork: yes. Chat: the skill loads on demand, because chat ignores hooks. Claude Code signed into the account: yes, synced |
| Codex | `./install.sh --codex` writes a marked block into `~/.codex/AGENTS.md` | Yes |
| Gemini CLI | `gemini extensions install https://github.com/A-Eugene/house-style` (context file `SKILL.md`) | Yes, untested |

Install it one way per machine. A plugin added to the claude.ai account also syncs
into Claude Code there, and a second copy would put the same text in twice.
