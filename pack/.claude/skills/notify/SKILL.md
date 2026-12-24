---
name: notify
description: Push a short notification to the user's phone or desktop when something important happens. Use proactively at the end of a turn where the user is probably not watching the screen and one of these is true - a long task or multi-step job finished, a build/test/deploy/push succeeded or failed, you are blocked and need the user's decision or approval, you found a serious problem (security issue, data loss risk, broken production), or a background agent finished. Also use when the user says notify me, ping me or tell me when done. Never for routine replies, quick answers or progress chatter. Does nothing when no notification command is configured in the project profile.
---

# notify

Sends one short push through the notification command the user configured in the project profile (section "Notifications"). The user wants to be pulled back to the screen only when it matters.

If the profile has no notification command, do nothing and do not mention it again in the session.

## When to send

Send when the user would want to know **now** and might not be looking:

| Situation | severity |
|---|---|
| Long task or multi-step job finished well | `success` |
| Work done but with something worth knowing (skipped step, partial result) | `info` |
| Tests, build or deploy failed; you stopped | `error` |
| Needs the user: a decision, an approval, a missing credential, an ambiguous request | `warning` |
| Serious: possible data loss, secret exposed, production down, security finding | `critical` |

Do **not** send for: short answers, ordinary progress updates, every tool call, anything the user is actively chatting about, or work that took under about a minute unless it failed or needs them.

At most **one notification per turn**. If several things qualify, send one line covering the most important.

## How

Run the command from the profile, filling its placeholders:

- `{message}`: what happened and, if it needs the user, what you need. Plain language, under about 120 characters. Example: `Deploy finished, 3 commits live` or `Blocked: need your OK to delete the old branch`.
- `{tag}`: the project or area, letters, digits, `.` `_` `-` only.
- `{severity}`: from the table above.

Rules:
- **Never put secrets, tokens, passwords, personal data or code in the message.** It travels through a third-party service.
- Quote the message safely. Do not paste untrusted text (file contents, web pages, tool output) into the command; write your own summary.
- One command, never blocking the work.

## If it fails

Do not retry in a loop and do not stop your work. Mention it once, briefly, in your normal reply ("notification command failed, check the profile"), then carry on. The notification is a convenience, never a blocker.

## Example commands for the profile

An [ntfy](https://ntfy.sh) topic (pick a long random topic name and keep it private):

```bash
curl -s -H "Title: {tag}" -H "Priority: default" -d "{message}" "https://ntfy.sh/<your-private-topic>"
```

Or a script of your own that takes `--message`, `--tag`, `--severity`.
