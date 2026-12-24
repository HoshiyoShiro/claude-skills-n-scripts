---
name: repo-sweep
description: Read-only sweep of every git repo under the projects root - uncommitted files, unpushed or behind commits, branches with no upstream, repos with no remote, stale duplicate clones. Use when the user says repo sweep, what is uncommitted, what is unpushed, state of my projects, is everything backed up, or before a handover, a disk change or a long break. Reports only; never commits, pushes, pulls or deletes.
---

# repo-sweep

One command gives the git state of all projects, so nothing sits unpushed on one disk.

## Run

```bash
bash .claude/skills/repo-sweep/sweep.sh "<projects-root>" | column -t -s $'\t'
```

- Another root: pass it as the first argument.
- `--fetch` updates remote-tracking refs first, so `behind` is current. Without it, `behind` is as of the last fetch; say so in the report.
- Also check your user-level `~/.claude` folder if it is a git repo: `bash sweep.sh ~/.claude`.

## Read the table

| Signal | Meaning | Suggest |
|---|---|---|
| `dirty` > 0 | tracked files changed, not committed | commit in logical pieces (`checkin-merge`) |
| `untracked` > 0 | new files git does not know | check `.gitignore` first, then add. Look for logs, `.env`, wheels, APKs |
| `ahead` > 0 | commits not on the remote | push |
| `behind` > 0 | remote has newer commits | pull (after checking local changes) |
| `NO-UPSTREAM` | branch never pushed | `git push -u origin <branch>` |
| `NO-REMOTE` | only copy is this disk | create a private remote |
| same `remote` on two folders | duplicate clone | name the stale one (older `last_commit`, more `behind`) |

## Report

Order by risk of losing work: no remote, no upstream, ahead, dirty, untracked, behind, duplicates. One line per finding with the folder and the count. Clean repos in one closing line, not one each.

Leave out of findings any folder the profile lists as third-party or excluded.

## Rules

- Read-only. Do not commit, push, pull, stash, clean or delete. Offer the next step; act only when asked.
- For untracked files that look like secrets or logs, name the path, never print contents.
- Deleting a duplicate folder needs the user's explicit OK in this session.
