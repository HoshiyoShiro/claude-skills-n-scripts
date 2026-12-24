---
name: portfolio-sync
description: Find where the portfolio site has fallen behind the real projects, and draft the updates. Compares each portfolio page and its entry in content/projects.json with the project's README, recent commits, stack versions and screenshots. Use when the user says portfolio sync, is my portfolio up to date, update the portfolio for <project>, add <project> to the portfolio, or after shipping a notable feature. Reports first; edits pages only when asked; never pushes or deploys unasked.
---

# portfolio-sync

Site: the portfolio folder named in the profile section "Maintenance sweeps" (assumed: static HTML, one page per project, data in `content/*.json`, screenshots in `images/`). Read the site's `README.md` and any `PRODUCT.md` first for the site's own conventions and voice.

## 1. Map pages to projects

A page's name can follow the GitHub repo name instead of the local folder name. Take the page-to-folder map from the profile (`Portfolio page map`), or from the site's own project data if it records the repo.


Confirm against `content/projects.json`; it is the source of truth. A project folder with no page, or a page with no folder, is a finding.

## 2. Measure staleness per project

```bash
# when the page last changed
git -C <portfolio-folder> log -1 --format=%cs -- <page>.html
# what the project did since then
git -C <project> log --since=<that date> --format='%cs %s'
```

Then check, page against project:

- **Features:** claims on the page versus the README and the commits since. New notable features missing; removed features still claimed.
- **Stack and versions:** framework and runtime versions on the page versus `package.json`, `requirements.txt`, Dockerfile.
- **Numbers:** test counts, endpoint counts, page counts. Re-count; do not trust the page.
- **Links:** repo link matches the repo's real visibility (a private repo should not carry a public "view source" link); live-demo links present only if a deploy exists.
- **Screenshots:** image older than the last UI change in the project.

## 3. Report

| Project | Page last edited | Commits since | What is out of date | Size of fix |
|---|---|---|---|---|

Most stale first. Skip projects with nothing to change in one closing line.

## 4. Update, only when asked

- Edit the HTML and the matching `content/*.json` entry together, so they do not disagree.
- Keep the page's existing structure, classes and tone. Copy from a sibling page for a new project instead of inventing a layout.
- Claims must come from the code or README. No invented metrics, users or results.
- Private projects: describe what it does; no internal URLs, hostnames, IPs, key names or customer data. Nothing about the home network or private tooling beyond what the owner has chosen to publish.
- New screenshots: take them from the running app (`browser-setup`), save under the site's `images/` folder, and check that no real data or secrets are visible.
- Verify: open the page locally, check links and images load, check the project index lists it.
- Commit with `checkin-merge` conventions. Push or deploy only on the user's word.
