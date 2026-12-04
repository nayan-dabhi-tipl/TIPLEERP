---
description: Print the state of the current phase (done / pending / failed counts, next task, open defects). Changes nothing.
---

Run `python3 tools/phase_tasks.py status` and show its output. Then add, in at most five short lines:
- the branch (`git branch --show-current`) and whether the working tree is clean (`git status --short`);
- the last local commit (`git log --oneline -1`);
- if a task is FAILED or a defect is OPEN, the defect id, cause and proposed fix from the phase's `defects.md`;
- the single next action for the project lead (for example "type /next-step", or the STOP-USER task that is next).

Do not change any file, do not run any test and do not commit.
