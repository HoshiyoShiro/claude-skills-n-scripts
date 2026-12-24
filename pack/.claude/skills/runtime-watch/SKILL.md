---
name: runtime-watch
description: Check every place a runtime version is pinned (installed Node and Python, nvm, .nvmrc, package.json engines, Dockerfile base images, CI workflow files, render.yaml) against the current supported and security-patched releases, and list what is outdated or past end of life. Use when the user says runtime check, is my Node up to date, node security release, check Docker base images, or as part of a handover or monthly check. Reports only; installs, upgrades and removals happen only when asked.
---

# runtime-watch

One project can pin its runtime in five places. A security release means finding all of them.

## 1. What is installed

```bash
node -v; nvm list 2>/dev/null; python --version; py -0 2>/dev/null
ls "C:/Program Files/nodejs/node.exe" 2>/dev/null
```

More than one Node install (nvm plus `C:\Program Files\nodejs`) is itself a finding: say which one is first on `PATH` (`where node`).

## 2. What the projects pin

Search the projects root (see the profile section "Maintenance sweeps") (skip `node_modules`, `.venv`, `models` and the profile's excluded folders):

| Where | Pattern |
|---|---|
| `Dockerfile*`, `docker-compose*.yml` | `FROM node:`, `FROM python:`, `image:` |
| `.github/workflows/*.yml` | `node-version`, `python-version` |
| `.nvmrc`, `.node-version`, `.python-version` | whole file |
| `package.json` | `"engines"` |
| `render.yaml`, `vercel.json`, `wrangler.toml` | `NODE_VERSION`, `runtime`, `compatibility_date` |

## 3. What is current

Look it up; do not answer from memory, release lines move.

- Node: `https://nodejs.org/dist/index.json` (newest version per major line, with a `security` flag) and the release schedule at `https://github.com/nodejs/Release` for end-of-life dates.
- Python: `https://endoflife.date/api/python.json`.

These are public lookups. Send nothing about the user or the projects with them.

## 4. Report

| Location | Pinned | Latest in that line | Status |
|---|---|---|---|

Status is one of: current, patch behind, **security release missed**, **past end of life**. Order by status, worst first. Floating tags like `node:22-alpine` are only as new as the last image build: note that a rebuild and redeploy is what picks up the patch, and name the projects that deploy from Docker or a host.

## 5. Act, only when asked

- Install: `nvm install <version>` then `nvm use <version>`. Run each project's tests on the new version before changing its pins.
- Change pins in every location for that project in one commit, so local, CI and deploy agree.
- Removing an old install is a delete: needs the user's explicit OK.
- Do not redeploy unasked.
