---
name: dep-audit
description: Audit dependencies for known vulnerabilities across all projects (npm audit for Node, pip-audit for Python) and return one table of critical and high findings with whether a non-breaking fix exists. Use when the user says dep audit, audit dependencies, npm audit everything, any vulnerable packages, or as part of a project handover or monthly check. Reports first; applies fixes only when asked, one project at a time, never with --force.
---

# dep-audit

## 1. Find what can be audited

From the projects root (see the profile section "Maintenance sweeps"), depth 3, skipping `node_modules`, `.venv`, `venv`, `models`, `downloads` and the folders the profile excludes:

- Node: every folder with `package-lock.json`. A `package.json` with no lockfile is "not auditable": list it, do not create a lockfile unasked.
- Python: every `requirements*.txt` or `pyproject.toml`.

## 2. Audit (read-only)

Node, per folder:

```bash
npm audit --json --prefix "<folder>"
```

Read `metadata.vulnerabilities` for counts. For each critical or high entry in `vulnerabilities`, take the package name and `fixAvailable`: `true` = fix inside the current major, an object with `isSemVerMajor: true` = needs a major bump.

Python, per requirements file:

```bash
pip-audit -r "<file>" -f json
```

If `pip-audit` is missing, say so and ask before installing (`pip install pip-audit`). Do not skip Python silently.

## 3. Report

| Project | Critical | High | Fix without major bump | Needs major bump |
|---|---|---|---|---|

Then: not-auditable folders, tools that were missing, and what was not checked (Android/Gradle is not covered). Dev-only tooling (`concurrently`, `vite`) is lower risk than runtime packages (`express`, `fastify`, `multer`); say which is which.

## 4. Fix, only when asked

Per project, in this order:

1. Clean git state first (`repo-sweep`). Do not mix audit fixes with unrelated uncommitted work.
2. `npm audit fix` (never `--force`).
3. Run the project's tests and build. If there are none, start the app once and say that is all the verification there was.
4. Show the diff of `package.json` and the lockfile summary; commit only when asked.
5. Major bumps: name the package, the jump, and the changelog section to read. The user decides.

Projects with Docker images or hosted deploys need a rebuild and redeploy for the fix to be live. Name them; do not deploy unasked.
