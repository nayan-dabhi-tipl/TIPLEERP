#!/usr/bin/env python3
"""PreToolUse guard for Claude Code (project hook, see .claude/settings.json).

Reads the tool call as JSON on stdin and exits with code 2 (block, message on stderr) when it breaks a project rule:
  - raw "apex import" (only tools/apex_import.sh is allowed)                      CLAUDE.md section 7
  - git push (the project lead pushes)                                            CLAUDE.md section 2
  - git reset --hard on main/master unless HEAD carries a tag                     safety rule
  - rm -r / rm -rf with a target outside the repository, ~/dcm-backups or the Claude scratchpad
  - DDL (create / alter / drop / truncate) on an object that does not start with dcm_ or ptl_ (or zz for test objects)
  - find with -delete, -exec, -execdir, -ok or -okdir
  - shred on a path outside the repository, /tmp or ~/.cache/ptl-test (resolved; no other folder under home)
  - any Bash command that names a secret path (SQLcl connections, wallets, .env, *.pem, *.key, ~/.claude.json)
  - sort with -o / --output to a file outside the repository
Run "python3 tools/hooks/guard.py --self-test" to check all rules with blocked and allowed examples.
Anything else exits 0. The hook never reads or prints secrets.
"""
import json
import os
import re
import shlex
import subprocess
import sys

OK_PREFIXES = ("dcm_", "ptl_", "zz")


def block(msg):
    sys.stderr.write("BLOCKED by tools/hooks/guard.py: " + msg + "\n")
    sys.exit(2)


def repo_root():
    here = os.path.dirname(os.path.abspath(__file__))
    return os.path.abspath(os.path.join(here, "..", ".."))


def git(*args):
    try:
        return subprocess.run(["git", "-C", repo_root(), *args], capture_output=True, text=True, timeout=10).stdout.strip()
    except Exception:
        return ""


def check_sql(text):
    low = re.sub(r"--[^\n]*|/\*.*?\*/", " ", text.lower(), flags=re.S)
    if re.search(r"\bapex\s+import\b", low):
        block('raw "apex import" is not allowed; use tools/apex_import.sh <app_id> <folder>')
    pat = re.compile(
        r"\b(create(?:\s+or\s+replace)?|alter|drop|truncate)\s+(?:unique\s+|global\s+temporary\s+|materialized\s+|public\s+)?"
        r"(table|view|package(?:\s+body)?|sequence|index|trigger|procedure|function|type(?:\s+body)?|synonym|user|role|"
        r"scheduler_job|job|constraint)\s+(?:if\s+(?:not\s+)?exists\s+)?(?:\w+\.)?\"?(\w+)"
    )
    for m in pat.finditer(low):
        verb, kind, name = m.group(1), m.group(2), m.group(3)
        if kind in ("user", "role") and verb.startswith(("drop", "create", "alter")):
            block("%s %s: users and roles of the database are never changed by the agent" % (verb, kind))
        if kind in ("index", "constraint", "trigger") and name.startswith(OK_PREFIXES):
            continue
        if not name.startswith(OK_PREFIXES):
            block("%s %s %s: only objects starting with dcm_ or ptl_ (or zz test objects) may be changed" % (verb, kind, name))


def inside(path, roots):
    p = os.path.realpath(os.path.expanduser(path))
    return any(p == r or p.startswith(r + os.sep) for r in roots)

SECRET_PATTERNS = [
    (r"\.dbtools/connections", "~/.dbtools/connections"),
    (r"Wallet_", "a Wallet_* folder"),
    (r"cwallet\.sso", "cwallet.sso"),
    (r"ewallet\.p12", "ewallet.p12"),
    (r"(?:^|[/\s'\"=:(])\.env(?:\.[\w.-]+)?(?=$|[\s'\";|&)<>])", ".env file"),
    (r"[\w*?\]\[}{-]\.(?:pem|key)(?=$|[\s'\";|&)<>])", "a *.pem or *.key file"),
    (r"(?:^|[/\s'\"=:(~])\.claude\.json(?=$|[\s'\";|&)<>])", "~/.claude.json"),
]


def command_segments(cmd):
    """Split a command line into simple commands; strip leading ( $( ` and sudo so the command word comes first."""
    for part in re.split(r"[;&|\n]+", cmd):
        seg = re.sub(r"^[\s(`{]*(?:\$\()?\s*(?:sudo\s+)?", "", part)
        if seg:
            yield seg


def split_tokens(seg):
    try:
        return shlex.split(seg)
    except ValueError:
        block("cannot parse command: " + seg)


def command_word(toks):
    return os.path.basename(toks[0]) if toks else ""


def resolve(path):
    if "$" in path or "`" in path:
        block("path with a shell variable or substitution cannot be checked: " + path)
    full = os.path.expanduser(path)
    if not os.path.isabs(full):
        full = os.path.join(os.getcwd(), full)
    return full


def check_secrets(cmd):
    for pat, what in SECRET_PATTERNS:
        if re.search(pat, cmd):
            block("the command names a secret path (%s); credentials and wallets are never read or copied by the agent" % what)


def check_find(toks):
    for t in toks[1:]:
        if t in ("-delete", "-exec", "-execdir", "-ok", "-okdir"):
            block("find %s is not allowed; list with find, then act with a separate, explicit command" % t)


def check_shred(toks):
    roots = [repo_root(), "/tmp", os.path.realpath(os.path.expanduser("~/.cache/ptl-test"))]
    skip = False
    for t in toks[1:]:
        if skip:
            skip = False
            continue
        if t in ("-n", "-s", "--iterations", "--size", "--random-source"):
            skip = True
            continue
        if t.startswith("-"):
            continue
        if not inside(resolve(t), roots):
            block("shred outside the repository, /tmp or ~/.cache/ptl-test: %s" % t)


def check_sort(toks):
    roots = [repo_root()]
    i = 1
    while i < len(toks):
        t = toks[i]
        target = None
        if t == "--output":
            target = toks[i + 1] if i + 1 < len(toks) else ""
        elif t.startswith("--output="):
            target = t.split("=", 1)[1]
        elif re.match(r"^-[A-Za-z]", t):
            for n, ch in enumerate(t[1:], 1):
                if ch in "ktST":      # option with its own value; the rest of the token is that value
                    break
                if ch == "o":
                    target = t[n + 1:] or (toks[i + 1] if i + 1 < len(toks) else "")
                    break
        if target is not None:
            if not target or not inside(resolve(target), roots):
                block("sort -o / --output to a file outside the repository: %s" % target)
        i += 1


def check_bash(cmd):
    # only a command that really runs SQLcl, or git at command position, is checked: prose in a heredoc is not blocked
    if re.search(r"(?:^|[\s/;|&])sql(?:cl)?\b", cmd) and re.search(r"\bapex\s+import\b", cmd):
        block('raw "apex import" is not allowed; use tools/apex_import.sh <app_id> <folder>')
    if re.search(r"(?:^|[;&|\n]\s*)(?:\S*/)?git\s+(?:-\S+\s+\S+\s+)*push\b", cmd):
        block("git push is not allowed; the project lead pushes")
    if re.search(r"(?:^|[;&|\n]\s*)(?:\S*/)?git\s+reset\s+--hard\b", cmd):
        branch = git("rev-parse", "--abbrev-ref", "HEAD")
        if branch in ("main", "master") and not git("tag", "--points-at", "HEAD"):
            block("git reset --hard on %s without a tag on HEAD; create a tag first" % branch)
    roots = [repo_root(), os.path.realpath(os.path.expanduser("~/dcm-backups"))]
    scratch = os.environ.get("CLAUDE_SCRATCHPAD") or ""
    if scratch:
        roots.append(os.path.realpath(scratch))
    roots.append("/tmp/claude-%d" % os.getuid())
    # rm is only checked where it is a command (start of a segment), so prose or code that mentions "rm -rf" is not blocked
    for part in re.split(r"[;&|\n]+", cmd):
        seg = part.strip()
        if not re.match(r"^(?:sudo\s+)?rm\s+(?:-\S*[rR]\S*|--recursive)\b", seg):
            continue
        try:
            toks = shlex.split(seg)
        except ValueError:
            block("cannot parse rm command: " + seg)
        args = [t for t in toks[toks.index("rm") + 1:] if not t.startswith("-")]
        for a in args:
            if a in ("/", "~", "$HOME", "*", ".", ".."):
                block("rm -r on %s" % a)
            if not inside(a if os.path.isabs(os.path.expanduser(a)) else os.path.join(os.getcwd(), a), roots):
                block("rm -r outside the repository: %s" % a)
    if re.search(r"(?:^|[;&|\n]\s*)(?:\S*/)?sql(?:cl)?\b", cmd) and re.search(r"\b(drop|truncate)\b", cmd, re.I):
        check_sql(cmd)
    check_secrets(cmd)
    for seg in command_segments(cmd):
        word = seg.split(None, 1)[0] if seg.split() else ""
        word = os.path.basename(word)
        if word not in ("find", "shred", "sort"):
            continue
        toks = split_tokens(seg)
        if command_word(toks) == "find":
            check_find(toks)
        elif command_word(toks) == "shred":
            check_shred(toks)
        else:
            check_sort(toks)


# (command, expected exit code); 2 = blocked, 0 = allowed
SELF_TEST = [
    # existing rules
    ("git push origin main", 2),
    ("git status", 0),
    ("sql -name x apex import -input apex/dcm-fin", 2),
    ("bash tools/apex_import.sh 1110 apex/dcm-fin --validate-only", 0),
    ("rm -rf /home/x/other", 2),
    ("rm -rf build/tmp", 0),
    # 1. find
    ("find . -name x", 0),
    ("find core -type f -name '*.sql' | sort", 0),
    ("find . -name x -delete", 2),
    ("find . -name x -exec rm {} \\;", 2),
    ("find . -name x -execdir ls {} +", 2),
    ("find . -name x -ok rm {} \\;", 2),
    ("find . -name x -okdir rm {} \\;", 2),
    ("cd tools && find . -type f -delete", 2),
    ("grep -n delete docs/work-log.md", 0),
    # 2. shred
    ("shred -u tools/logs/x.tmp", 0),
    ("shred -u /tmp/claude-1000/scratch/pw.txt", 0),
    ("shred -n 3 -u /tmp/x", 0),
    ("shred -u /home/nayan-dabhi/Documents/x.txt", 2),
    ("shred -u ~/.cache/ptl-test/pw.txt", 0),
    ("shred -u ~/.cache/ptl-test/sub/pw", 0),
    ("shred -u ~/.cache/other/pw.txt", 2),
    ("shred -u ~/.cache/ptl-test-evil/pw.txt", 2),
    ("shred -u ~/.cache/ptl-test/../other/pw.txt", 2),
    ("shred -u ~/pw.txt", 2),
    ("shred -u ../outside.txt", 2),
    ("shred -u $HOME/x", 2),
    ("echo ok && shred -u /etc/passwd", 2),
    # 3. secret paths in any command
    ("cat ~/.dbtools/connections/x/dbtools.properties", 2),
    ("grep -r pass ~/.dbtools/connections", 2),
    ("ls Wallet_TIPLERP", 2),
    ("cp Wallet_TIPLERP/cwallet.sso /tmp/x", 2),
    ("strings cwallet.sso", 2),
    ("base64 ewallet.p12", 2),
    ("head -5 .env", 2),
    ("cat core/.env.local", 2),
    ("less server.pem", 2),
    ("more keys/private.key", 2),
    ("python3 -c \"print(open('/home/u/.claude.json').read())\"", 2),
    ("node -e \"require('fs').readFileSync(process.env.HOME+'/.claude.json')\"", 2),
    ("cat ~/.claude.json", 2),
    ("cat docs/03-coding-standards.md", 0),
    ("cat .claude/settings.json", 0),
    ("cat .gitignore", 0),
    ("grep -n environment docs/04-environment-setup.md", 0),
    ("ls .claude/commands", 0),
    # 4. sort -o / --output
    ("sort a.txt", 0),
    ("sort -u a.txt -o tools/logs/sorted.txt", 0),
    ("sort --output=tools/logs/sorted.txt a.txt", 0),
    ("sort -o /home/nayan-dabhi/x.txt a.txt", 2),
    ("sort -o ../x.txt a.txt", 2),
    ("sort --output /etc/x a.txt", 2),
    ("sort --output=/tmp/x a.txt", 2),
    ("sort -uo /tmp/x a.txt", 2),
    ("sort -o/tmp/x a.txt", 2),
    ("sort -k2,2 -t, a.txt", 0),
]


def self_test():
    failures = 0
    for cmd, want in SELF_TEST:
        payload = json.dumps({"tool_name": "Bash", "tool_input": {"command": cmd}})
        r = subprocess.run([sys.executable, os.path.abspath(__file__)], input=payload, capture_output=True, text=True)
        ok = r.returncode == want
        failures += 0 if ok else 1
        print("%-4s want=%d got=%d  %s" % ("PASS" if ok else "FAIL", want, r.returncode, cmd))
    print("%d cases, %d failed" % (len(SELF_TEST), failures))
    sys.exit(1 if failures else 0)


def main():
    if len(sys.argv) > 1 and sys.argv[1] == "--self-test":
        self_test()
    try:
        data = json.load(sys.stdin)
    except Exception:
        sys.exit(0)
    tool = data.get("tool_name", "")
    inp = data.get("tool_input", {}) or {}
    if tool == "Bash":
        check_bash(inp.get("command", ""))
    elif tool.endswith("sqlcl_run"):
        check_sql(inp.get("sqlcl", ""))
    elif tool.endswith("sql_run"):
        check_sql(inp.get("sql", ""))
    sys.exit(0)


if __name__ == "__main__":
    main()
