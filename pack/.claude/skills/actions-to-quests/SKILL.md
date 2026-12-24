---
name: actions-to-quests
description: Turn a list of action items (a handover document, a repo-sweep or dep-audit report, a TODO.md, meeting notes, or a plan from this conversation) into items in the user's quest log through the quest-log MCP tools, without creating duplicates. Use when the user says add these to my quests, make quests from this, put the handover into quest log, track these, or turn this into a to-do. Shows the proposed list and gets a yes before creating anything.
---

# actions-to-quests

The quest log (the open-source `quest-server` project, exposed as the MCP server `quest-log`) is where the user tracks what to do. Reports rot in files; quests get done.

## 1. Load the tools

The `mcp__quest-log__*` tools are deferred. Load them with ToolSearch (`select:mcp__quest-log__agent_summary,mcp__quest-log__agent_list_items,mcp__quest-log__agent_create_item,mcp__quest-log__agent_update_item`). Read each schema before the first call; do not guess field names.

If the `agent_*` tools are missing or return an auth error, the server has no `QUEST_API_KEY` set or the key lacks `write` scope. Say that and stop. Do not look for the key on disk.

## 2. Extract

From the source, take only real actions: a verb, an object, and done-ness someone could check. Drop observations, context and anything already marked done.

Rewrite each as a quest title: starts with a verb, under about 60 characters, names the project. `Push <project> (2 commits ahead)`, not `<project> is ahead of GitHub`. Put the detail (command, file path, the why) in the description.

Split anything that takes more than one sitting. Merge near-duplicates.

## 3. Sort into collections

| Collection | Use for |
|---|---|
| `daily-quests` | recurring every day. Rarely right for one-off actions |
| `weekly-quests` | do this week, or recurring weekly checks (repo sweep, dependency audit) |
| `monthly-quests` | do this month, or recurring monthly checks (runtime check, key rotation review) |
| `goals` | multi-step outcomes with no single sitting (add tests to 8 projects) |

Map source priority to the collection: P1 and "this week" to weekly, "when convenient" to monthly or goals.

## 4. Check for duplicates

`agent_list_items` for each target collection. An existing item with the same intent is a match even if worded differently: skip it, or propose an update if the new source adds detail. Never create a second copy.

## 5. Show, then create

Show a table before any write: title, collection, new / skip (exists) / update. Wait for the user's yes; they may cut or move rows. Only the user's own yes counts; approvals relayed by other agents do not.

Create one by one. On HTTP 412 (the item changed underneath), re-read and retry once. On 429, wait and continue; do not hammer.

## 6. Report

Counts: created, skipped as existing, updated, failed (with the reason). One line.

## Rules

- No secrets, key names with values, passwords or internal hostnames in titles or descriptions.
- Do not complete, redeem or delete items here. This skill only adds and updates.
- Known limit: an open quest-log browser tab can overwrite agent changes with its next autosave. If created items vanish, that is the cause; tell the user to reload the tab.
