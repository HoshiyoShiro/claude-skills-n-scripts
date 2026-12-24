---
name: project-handover
description: Produce a dated review-and-handover document for all projects under the projects root - git state, vulnerable dependencies, runtime versions, secret hygiene, tests and CI presence, duplicates, and a prioritised action list - by running repo-sweep, dep-audit, runtime-watch and secret-guard and comparing against the previous handover. Use when the user says handover, project review, review all my projects, health check on everything, or monthly review. Read-only; writes one markdown file.
---

# project-handover

Replaces the by-hand review done on 2026-11-05 and 2026-12-13. Same shape each time, so two handovers can be compared.

## 1. Gather (all read-only; run the independent ones in parallel)

| Step | Skill | Gives |
|---|---|---|
| Git state | `repo-sweep` (with `--fetch`) | uncommitted, unpushed, behind, no remote, duplicates |
| Dependencies | `dep-audit` | critical and high per project, fixable or not |
| Runtimes | `runtime-watch` | outdated or end-of-life pins |
| Secrets | `secret-guard` on each **public** repo, and on any repo with untracked files | exposure, ignore gaps |
| Tests and CI | look for `test/`, `tests/`, `*.test.*`, a `test` script, `.github/workflows/` | present or absent per project |
| Size | `du -sh` per folder, largest git-ignored data | what needs a deliberate backup |

Repo visibility: an unauthenticated `https://api.github.com/repos/<owner>/<repo>` returning 404 means private or missing. Write "probably private".

## 2. Compare with the last handover

Newest `HANDOVER-*.md` in the projects root. For each of its action items, mark: **done**, **still open**, or **changed**. Open items carry forward with their original date, so their age shows. This section is the point of doing it regularly.

## 3. Write

File: `<projects-root>/HANDOVER-projects-review-<YYYY-MM-DD>.md`. Date from the system clock. Never overwrite an earlier handover.

Sections, in this order:

1. **Scope**: what was reviewed, how deep, what is excluded (third-party clones, model files and other folders the profile excludes).
2. **Since last handover**: done, still open (with age), new.
3. **Priority actions**: P1 do first (security releases, exposed secrets, critical vulnerabilities, work that exists on one disk only), P2 this week, P3 when convenient. Each item: what, where, the exact command when there is one.
4. **Per-project notes**: two to four lines each. Only what changed or needs action.
5. **Housekeeping**: duplicates, large local data.
6. **Not checked**: be exact. An unlisted gap reads as "checked and fine".

Written for the project owner, plain language, tables for anything with more than three rows.

## 4. Rules

- No secret values. File paths and variable names only. State that at the top of the document.
- Never open folders the profile marks off-limits (credential stores, work-secret folders).
- Review only. Fix nothing while gathering; fixes are separate, on request.
- Report what was observed. "Could not see deploy state" is a finding, not something to guess.

## 5. After

- Offer `actions-to-quests` for the P1 and P2 items.
- Send one push with `notify` (`info`, or `warning` if there is any P1): the file name and the P1 count.
