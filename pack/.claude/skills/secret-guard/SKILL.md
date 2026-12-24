---
name: secret-guard
description: Check a repo for secrets and risky files before it is committed, pushed or made public - key-like strings in tracked files and git history, .env and log files that are not git-ignored, .env.example drift, stray binaries. Use before the first push of a repo, before making a repo public, when the user says secret scan, is it safe to push, check for leaked keys, or after a key was pasted somewhere it should not be. Never prints a secret value.
---

# secret-guard

## Rule above all

Never print, quote, log or copy a secret value: not in the reply, not in a notification, not in a commit, not in memory. Report **file, line number and variable name** only. In shell, show names without values (`cut -d= -f1`).

## Checks

Run inside the repo. All read-only.

1. **Ignored correctly?** Each of these that exists must be ignored (`git check-ignore -q <path>`) and must not be tracked (`git ls-files --error-unmatch <path>`): `.env`, `.env.*` except `.env.example`, `.dev.vars`, `*.pem`, `*.key`, `credentials/`, `*.log`, `data/`, `.claude/`, `local.properties`.
2. **Untracked and not ignored:** `git status --porcelain --ignored=no | grep '^??'`. Flag logs, env files, wheels, APKs, archives.
3. **Tracked files, key patterns** (list file and line only):
   ```bash
   git grep -nIE '(sk-[A-Za-z0-9_-]{20,}|ghp_[A-Za-z0-9]{30,}|AKIA[0-9A-Z]{16}|xox[baprs]-[A-Za-z0-9-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|eyJ[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}\.)' -- . | cut -d: -f1,2
   git grep -nIiE '(api[_-]?key|secret|token|password|passwd)\s*[:=]\s*["'"'"'][^"'"'"']{12,}' -- . | cut -d: -f1,2
   ```
   Open each hit yourself to judge it (placeholder, variable name, test fixture, or real). Report the verdict, not the text.
4. **History:** same patterns over all commits, names only:
   ```bash
   git log --all -p -G'(sk-[A-Za-z0-9_-]{20,}|ghp_[A-Za-z0-9]{30,}|AKIA[0-9A-Z]{16}|BEGIN [A-Z ]*PRIVATE KEY)' --format='%h %cs %s' --name-only | grep -v '^$' | sort -u
   ```
5. **`.env.example` drift:** compare key names only.
   ```bash
   diff <(cut -d= -f1 .env | grep -v '^#' | sort -u) <(cut -d= -f1 .env.example | grep -v '^#' | sort -u)
   ```
6. **Large or binary tracked files:** `git ls-files | xargs -d '\n' du -k 2>/dev/null | sort -rn | head` and flag anything over about 5 MB.

## Verdict

- **Safe to push**: no real hits, ignores correct.
- **Fix first**: list each item with the one-line fix (add to `.gitignore`, `git rm --cached <path>`).
- **Secret exposed**: a real key is in a tracked file or in history. Then:
  1. Treat the key as burned. Rotation at the provider comes first; cleaning the repo does not un-leak it. Only the user rotates keys.
  2. If the repo is public or already pushed, say so plainly.
  3. History rewriting (`git filter-repo`, force-push) is destructive: describe it, do not run it without the user's explicit OK in this session.
  4. Send a `critical` push with the `notify` skill, naming the repo and variable, never the value.

## Limits to state

Pattern-based: unusual key formats and secrets inside binaries are missed. Say what was scanned and what was not.
