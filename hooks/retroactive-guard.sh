#!/usr/bin/env bash
# Warn when text written into a file narrates a change or the motive for a choice,
# instead of stating what is now true (house-style rule 4).
#
# Edit|Write|MultiEdit|NotebookEdit: PreToolUse scans the text about to be written.
# Bash: the command's text does not show what it writes, so PreToolUse leaves a
# timestamp marker and PostToolUse scans the files named in the command that
# changed since.
#
# Why a hook rather than a line in the agent instructions: the rule sat in the
# global instructions as full prose, always in context, and was violated four
# times in twelve hours on 2026-09-22. A hook fires on the artifact itself.
#
# Warns, never denies. A past-tense note IS allowed where a reader is about to
# repeat the mistake: "do not use X here, it deadlocks" prevents recurrence.
set -u

read -r -d '' payload || true
PAYLOAD="$payload" python3 <<'PY' 2>/dev/null
import json, os, re, subprocess, sys, time

try: d = json.loads(os.environ.get("PAYLOAD") or "{}")
except Exception: sys.exit(0)
event, tool = d.get("hook_event_name", ""), d.get("tool_name", "")
ti = d.get("tool_input") or {}
MARKS = "/tmp/retroactive-guard"
mark = os.path.join(MARKS, (d.get("session_id") or "nosession") + ".mark")

COMMENT = re.compile(r'^\s*(#|//|\*|/\*|--|"""|\'\'\'|>)')
TELL = re.compile(
    r"\b(used to|previously|formerly|no longer|originally|in the past|until now"
    r"|this replaces|replaces the|the old |before this|since before|by accident"
    r"|nothing (?:compared|did|checked|handled)|got it wrong|was wrong"
    r"|had been|we changed|now correctly|instead of the previous"
    # motive for a choice, stated inside the artifact
    r"|instead of always|so that (?:the |it |nobody |no one )?[\w ,'-]{0,50}?\b(?:does|do|would|will|could|can)?\s?not\b"
    r"|then chose|could be read as|to avoid (?:looking|appearing|showing|seeming))", re.I)
ALLOW = re.compile(r"\b(deadlock|do not use|never use|breaks if|will hang|corrupt)\b", re.I)
PROSE_EXT = ("md", "mdx", "rst", "txt", "tex")
TEXT_EXT = PROSE_EXT + ("ipynb", "py", "sh", "js", "ts")
DELTA_FILES = ("CHANGELOG", "HISTORY", "NEWS", "RELEASES", "RELEASE_NOTES",
               "MIGRATING", "UPGRADING", "COMMIT_EDITMSG")

def ext(p): return p.rsplit(".", 1)[-1].lower() if "." in p.rsplit("/", 1)[-1] else ""
def is_delta_file(p): return p.rsplit("/", 1)[-1].upper().split(".")[0] in DELTA_FILES
# Files that define the rule quote the phrasing they forbid.
RULE_FILES = ("/house-style/SKILL.md", "/hooks/retroactive-guard.sh")
def exempt(p): return is_delta_file(p) or p.endswith(RULE_FILES)

def notebook_lines(raw):
    """Cell text of a notebook: markdown cells as prose, code cells as code."""
    try: nb = json.loads(raw)
    except Exception: return [], []
    prose, code = [], []
    for c in nb.get("cells", []):
        src = c.get("source", "")
        src = "".join(src) if isinstance(src, list) else src
        (prose if c.get("cell_type") == "markdown" else code).extend(src.splitlines())
    return prose, code

def scan(path, prose_lines, code_lines):
    found = []
    for line, is_prose in [(l, True) for l in prose_lines] + [(l, False) for l in code_lines]:
        if not line.strip(): continue
        if not is_prose and not COMMENT.match(line): continue
        if ALLOW.search(line): continue
        m = TELL.search(line)
        if m: found.append((path, m.group(0).strip().lower(), line.strip()[:90]))
    return found

def split_by_kind(path, text):
    if ext(path) == "ipynb": return notebook_lines(text)
    lines = text.splitlines()
    return (lines, []) if ext(path) in PROSE_EXT else ([], lines)

def added_text(path):
    """Lines this file gained: against git HEAD when tracked, else the whole file."""
    try: now = open(path, encoding="utf-8", errors="replace").read()
    except Exception: return [], []
    repo = os.path.dirname(path)
    try:
        old = subprocess.run(["git", "-C", repo, "show", "HEAD:./" + os.path.basename(path)],
                             capture_output=True, text=True, timeout=5)
        old = old.stdout if old.returncode == 0 else None
    except Exception: old = None
    np_, nc = split_by_kind(path, now)
    if old is None: return np_, nc
    op, oc = split_by_kind(path, old)
    ops, ocs = set(op), set(oc)
    # ponytail: set difference, so a line moved within the file reads as unchanged
    return [l for l in np_ if l not in ops], [l for l in nc if l not in ocs]

def report(found, event_name):
    if not found: return
    seen, uniq = set(), []
    for p, t, l in found:
        if (p, t) not in seen: seen.add((p, t)); uniq.append((p, t, l))
    sample = "; ".join("%r in %r (%s)" % (t, l, p) for p, t, l in uniq[:3])
    msg = (
      "retroactive-guard: text written into a file narrates a change or the motive for a "
      "choice rather than stating what is now true (" + sample + "). The reader arrives "
      "today and never saw the earlier version or the deliberation, so a sentence needing "
      "either to parse is noise, and one describing the old behaviour is FALSE once the "
      "change lands. The reason for a change or a choice belongs in the commit message or "
      "the reply, not in the artifact. Being asked to document what you changed asks for the "
      "new STATE, not the delta. Keep a past-tense note ONLY where a reader is about to repeat "
      "the mistake: \"do not use X here, it deadlocks\" prevents recurrence. Test each flagged "
      "line: would it make sense to someone who arrived today? If not, delete it rather than "
      "rephrase it.")
    print(json.dumps({"hookSpecificOutput": {"hookEventName": event_name, "additionalContext": msg}}))

if tool == "Bash" and event == "PreToolUse":
    os.makedirs(MARKS, exist_ok=True)
    open(mark, "w").close()
    sys.exit(0)

if tool == "Bash" and event == "PostToolUse":
    cmd, cwd = ti.get("command") or "", d.get("cwd") or "/root"
    try: since = os.path.getmtime(mark) - 1
    except Exception: since = time.time() - 600
    # ponytail: only paths named in the command; a script that writes files it never
    # names is not seen. Upgrade path: snapshot mtimes of the session's repos.
    paths = set()
    for m in re.finditer(r"(?:~|\.{0,2}/)?[\w@%+=:,./-]*\w\.(?:" + "|".join(TEXT_EXT) + r")\b", cmd):
        p = os.path.expanduser(m.group(0))
        paths.add(os.path.normpath(p if p.startswith("/") else os.path.join(cwd, p)))
    found = []
    for p in sorted(paths)[:40]:
        try:
            if not os.path.isfile(p) or os.path.getmtime(p) < since or os.path.getsize(p) > 2_000_000:
                continue
        except Exception: continue
        if exempt(p): continue
        found += scan(p, *added_text(p))
    report(found, "PostToolUse")
    sys.exit(0)

if event == "PreToolUse" and tool in ("Edit", "Write", "MultiEdit", "NotebookEdit"):
    path = ti.get("file_path") or ti.get("notebook_path") or ""
    if not path or exempt(path): sys.exit(0)
    added = [ti.get("new_string") or "", ti.get("content") or "", ti.get("new_source") or ""]
    added += [(e or {}).get("new_string") or "" for e in (ti.get("edits") or [])]
    blob = "\n".join(x for x in added if x)
    if not blob.strip(): sys.exit(0)
    if ext(path) == "ipynb" and tool == "Write":
        prose, code = notebook_lines(blob)
    elif ext(path) == "ipynb":  # NotebookEdit carries one cell's source
        prose, code = (blob.splitlines(), []) if ti.get("cell_type") != "code" else ([], blob.splitlines())
    else:
        prose, code = split_by_kind(path, blob)
    report(scan(path, prose, code), "PreToolUse")
PY
exit 0
