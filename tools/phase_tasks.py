#!/usr/bin/env python3
"""phase_tasks.py - reads a phase task list (docs/phases/<phase>/tasks.md) for the /next-step and /phase-status commands.

Usage:
  python3 tools/phase_tasks.py status  [tasks.md]     counts, next task, open defects (changes nothing)
  python3 tools/phase_tasks.py next    [tasks.md]     print the first PENDING task completely (changes nothing)
  python3 tools/phase_tasks.py show T05 [tasks.md]    print one task
  python3 tools/phase_tasks.py set T05 DONE [tasks.md]   set the status line of one task (PENDING, DONE, FAILED, SKIPPED)
  python3 tools/phase_tasks.py dry-run [T05] [tasks.md]  print what /next-step would do for the task (changes nothing)
Default tasks file: the one named in docs/phases/CURRENT (a single line, for example phase-03b-productization).
Task format (see tasks.md): a heading "### Txx - title" followed by lines "- **Type:** AUTO|STOP-USER" and "- **Status:** ...".
"""
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
STATUSES = ("PENDING", "DONE", "FAILED", "SKIPPED", "MOVED")  # MOVED: moved to another phase by a decision (D-127)
HEAD = re.compile(r"^### (T\d+[a-z]?) - (.+?)\s*$")


def default_file():
    cur = os.path.join(ROOT, "docs", "phases", "CURRENT")
    name = open(cur).read().strip() if os.path.exists(cur) else "phase-03b-productization"
    return os.path.join(ROOT, "docs", "phases", name, "tasks.md")


def parse(path):
    lines = open(path, encoding="utf-8").read().split("\n")
    tasks, cur = [], None
    for i, line in enumerate(lines):
        m = HEAD.match(line)
        if m:
            cur = {"id": m.group(1), "title": m.group(2), "start": i, "end": len(lines), "type": "?", "status": "?", "status_line": None}
            if tasks:
                tasks[-1]["end"] = i
            tasks.append(cur)
            continue
        if cur is not None:
            if line.startswith("## ") and not line.startswith("### "):
                cur["end"] = i
                cur = None
                continue
            mt = re.match(r"^- \*\*Type:\*\*\s*(\S+)", line)
            ms = re.match(r"^- \*\*Status:\*\*\s*(\S+)", line)
            if mt:
                cur["type"] = mt.group(1)
            if ms:
                cur["status"] = ms.group(1)
                cur["status_line"] = i
    return lines, tasks


def open_defects(path):
    d = os.path.join(os.path.dirname(path), "defects.md")
    out = []
    if os.path.exists(d):
        for line in open(d, encoding="utf-8"):
            if re.match(r"^\|\s*DEF-", line) and re.search(r"\|\s*OPEN\s*\|", line):
                out.append(line.strip())
    return out


def cmd_status(path):
    lines, tasks = parse(path)
    cnt = {s: sum(1 for t in tasks if t["status"] == s) for s in STATUSES}
    print("Phase tasks file: %s" % os.path.relpath(path, ROOT))
    print("Tasks: %d   DONE %d   PENDING %d   FAILED %d   SKIPPED %d   MOVED %d" % (len(tasks), cnt["DONE"], cnt["PENDING"], cnt["FAILED"], cnt["SKIPPED"], cnt["MOVED"]))
    print("Types: AUTO %d   STOP-USER %d" % (sum(1 for t in tasks if t["type"] == "AUTO"), sum(1 for t in tasks if t["type"] == "STOP-USER")))
    failed = [t for t in tasks if t["status"] == "FAILED"]
    nxt = next((t for t in tasks if t["status"] == "PENDING"), None)
    if failed:
        print("FAILED: " + ", ".join("%s (%s)" % (t["id"], t["title"]) for t in failed))
    if nxt:
        print("Next task: %s - %s  [%s]" % (nxt["id"], nxt["title"], nxt["type"]))
        stop = next((t for t in tasks if t["status"] == "PENDING" and t["type"] == "STOP-USER"), None)
        if stop and stop is not nxt:
            print("Next STOP-USER task: %s - %s" % (stop["id"], stop["title"]))
    else:
        print("Next task: none (no PENDING task)")
    defects = open_defects(path)
    print("Open defects: %d" % len(defects))
    for d in defects:
        print("  " + d)
    bad = [t for t in tasks if t["type"] not in ("AUTO", "STOP-USER") or t["status"] not in STATUSES]
    if bad:
        print("WARNING: tasks with a missing or unknown Type/Status: " + ", ".join(t["id"] for t in bad))


def block(lines, t):
    return "\n".join(lines[t["start"]:t["end"]]).rstrip()


def cmd_next(path):
    lines, tasks = parse(path)
    t = next((x for x in tasks if x["status"] == "PENDING"), None)
    if not t:
        print("No PENDING task.")
        return 0
    print(block(lines, t))


def cmd_show(path, tid):
    lines, tasks = parse(path)
    t = next((x for x in tasks if x["id"] == tid), None)
    if not t:
        print("No such task: " + tid)
        return 1
    print(block(lines, t))
    return 0


def cmd_set(path, tid, status):
    if status not in STATUSES:
        print("Status must be one of: " + ", ".join(STATUSES))
        return 1
    lines, tasks = parse(path)
    t = next((x for x in tasks if x["id"] == tid), None)
    if not t or t["status_line"] is None:
        print("No such task or no status line: " + tid)
        return 1
    lines[t["status_line"]] = "- **Status:** " + status
    open(path, "w", encoding="utf-8").write("\n".join(lines))
    print("%s -> %s" % (tid, status))
    return 0


def cmd_dry(path, tid):
    lines, tasks = parse(path)
    t = next((x for x in tasks if x["id"] == tid), None) if tid else next((x for x in tasks if x["status"] == "PENDING"), None)
    if not t:
        print("No task to show.")
        return 1
    text = block(lines, t)
    print("DRY RUN of /next-step (nothing is changed)")
    print("Task: %s - %s   Type: %s   Status: %s" % (t["id"], t["title"], t["type"], t["status"]))
    print("Steps /next-step would take:")
    print("  1. read CLAUDE.md, the phase README, tasks.md, last 3 work-log entries")
    if t["type"] == "STOP-USER":
        print("  2. STOP and print the instructions of this task and its result template for the project lead (no command is run)")
    else:
        print("  2. run the 'Do' steps of the task:")
        grab = False
        for l in text.split("\n"):
            if l.startswith("- **Do:**"):
                grab = True
                continue
            if grab and re.match(r"^- \*\*", l):
                break
            if grab and l.strip():
                print("       " + l.rstrip())
        print("  3. run the tests and compare with the pass rule:")
        grab = False
        for l in text.split("\n"):
            if l.startswith("- **Test"):
                print("       " + l.split("**", 2)[-1].strip())
                grab = True
                continue
            if grab and re.match(r"^- \*\*", l):
                break
            if grab and l.strip():
                print("       " + l.rstrip())
        print("  4. PASS: set DONE, update the docs of the task and the work log, local commit 'phase-03b %s: %s' (no push), continue with the next task" % (t["id"], t["title"]))
        print("  5. FAIL: up to 2 fix attempts; then run the Undo step, set FAILED, write the defect to defects.md and STOP")
    return 0


def main():
    a = sys.argv[1:]
    if not a:
        print(__doc__)
        return 0
    c, rest = a[0], a[1:]
    def tf(args):
        return next((x for x in args if x.endswith(".md")), default_file())
    if c == "status":
        cmd_status(tf(rest))
    elif c == "next":
        return cmd_next(tf(rest)) or 0
    elif c == "show":
        return cmd_show(tf(rest), rest[0])
    elif c == "set":
        return cmd_set(tf(rest), rest[0], rest[1])
    elif c == "dry-run":
        tid = rest[0] if rest and re.match(r"^T\d+[a-z]?$", rest[0]) else None
        return cmd_dry(tf(rest), tid)
    else:
        print(__doc__)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
