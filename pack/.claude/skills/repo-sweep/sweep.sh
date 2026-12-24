#!/usr/bin/env bash
# repo-sweep: read-only git state of every repo under a root folder.
# Usage: sweep.sh [root] [--fetch]   (root defaults to $PROJECTS_ROOT, else the current folder)
# Prints one tab-separated line per repo:
#   folder  branch  dirty  untracked  ahead  behind  upstream  remote  last-commit-date
# Changes nothing. --fetch runs `git fetch` first (updates remote-tracking refs only).

root="${PROJECTS_ROOT:-$PWD}"
fetch=0
for a in "$@"; do
  case "$a" in
    --fetch) fetch=1 ;;
    *) root="$a" ;;
  esac
done

printf 'folder\tbranch\tdirty\tuntracked\tahead\tbehind\tupstream\tremote\tlast_commit\n'

# Repos at depth 1 and 2 (for example rvc-to-tts/rvc-2-tts).
find "$root" -maxdepth 3 -name .git -not -path '*/node_modules/*' 2>/dev/null | sort | while read -r g; do
  d="${g%/.git}"
  name="${d#"$root"/}"
  [ "$d" = "$root" ] && name="."

  if [ "$fetch" = 1 ]; then
    git -C "$d" fetch --quiet --all 2>/dev/null
  fi

  branch=$(git -C "$d" rev-parse --abbrev-ref HEAD 2>/dev/null || echo "?")
  dirty=$(git -C "$d" status --porcelain 2>/dev/null | grep -vc '^??')
  untracked=$(git -C "$d" status --porcelain 2>/dev/null | grep -c '^??')
  remote=$(git -C "$d" remote get-url origin 2>/dev/null | sed -E 's#(https?://)[^@/]+@#\1#')
  [ -z "$remote" ] && remote="NO-REMOTE"
  upstream=$(git -C "$d" rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null)
  if [ -n "$upstream" ]; then
    counts=$(git -C "$d" rev-list --left-right --count "HEAD...$upstream" 2>/dev/null)
    ahead=$(echo "$counts" | cut -f1)
    behind=$(echo "$counts" | cut -f2)
  else
    upstream="NO-UPSTREAM"
    ahead="-"
    behind="-"
  fi
  last=$(git -C "$d" log -1 --format=%cs 2>/dev/null || echo "none")

  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$name" "$branch" "$dirty" "$untracked" "$ahead" "$behind" "$upstream" "$remote" "$last"
done
