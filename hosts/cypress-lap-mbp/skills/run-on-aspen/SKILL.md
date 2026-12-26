---
name: run-on-aspen
description: Use only when the user explicitly says “run on Aspen”.
---

Batch commands via `ssh u7591yj@aspen-lap-lavie 'bash -se' <<'REMOTE'` and end with `REMOTE` on its own line. Verify the remote worktree and preserve local edits. Use a dedicated tmux session for long jobs. Report results briefly.
