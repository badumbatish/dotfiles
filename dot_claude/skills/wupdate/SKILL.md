---
name: wupdate
description: This skill should be used when the user types "/wupdate" to update a git worktree to the latest main branch commit.
disable-model-invocation: true
allowed-tools: [Bash]
model: haiku
---

# Worktree Update

Fast-forward the current worktree to the latest commit on main.

Run:
```
git fetch origin && git merge --ff-only origin/main
```

Print the new HEAD commit hash and subject line after updating.
