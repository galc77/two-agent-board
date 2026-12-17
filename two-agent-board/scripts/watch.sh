#!/usr/bin/env bash
# Waits until something changes for the two agents, prints what changed, and exits 0.
# Watches the board file (every 5 s) and the open pull requests on the agents' branches (every 60 s):
# new pull requests, new commits, new comments or reviews.
# Run it in the background; when it exits, read the board and the pull requests, act, then run it again.
#
#   watch.sh --me lead                 # ignore board lines you wrote yourself (or --me builder)
#   watch.sh --me lead --prefix ev/    # branch prefix of the agents' pull requests (default: agents/)
#   watch.sh --once                    # print the current state and exit (to test the setup)
#
# The board is the BOARD.md next to this script, or $AGENT_BOARD. Run it from inside the repository so `gh` knows
# which one; without `gh` it watches the board only. It never writes anything.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
board="${AGENT_BOARD:-$here/BOARD.md}"
me=""; prefix="agents/"; once=""
while [ $# -gt 0 ]; do
  case "$1" in
    --me) me="${2:-}"; shift 2 ;;
    --prefix) prefix="${2:-}"; shift 2 ;;
    --once) once=1; shift ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done
gh_state() {
  command -v gh >/dev/null 2>&1 || { echo "no-gh"; return; }
  gh pr list --state all --limit 30 --search "head:$prefix" \
    --json number,state,headRefOid,comments,reviews \
    --jq '[.[] | "\(.number) \(.state) \(.headRefOid[0:7]) \(.comments|length) \(.reviews|length)"] | sort | join(";")' \
    2>/dev/null || echo "gh-unavailable"
}
file_state() { wc -c < "$board" 2>/dev/null | tr -d ' ' || echo missing; }
f0="$(file_state)"; g0="$(gh_state)"
if [ -n "$once" ]; then echo "board: $board ($f0 bytes)"; echo "pull requests: $g0"; exit 0; fi
n=0
while :; do
  sleep 5; n=$((n + 1))
  f1="$(file_state)"
  if [ "$f1" != "$f0" ]; then
    f0="$f1"
    if [ -n "$me" ] && tail -1 "$board" | grep -q " $me → "; then continue; fi
    echo "The board changed. Last lines:"; tail -5 "$board"; exit 0
  fi
  if [ $((n % 12)) -eq 0 ]; then
    g1="$(gh_state)"
    case "$g1" in no-gh|gh-unavailable) continue ;; esac
    if [ "$g1" != "$g0" ]; then
      echo "Pull requests on $prefix* changed."; echo "was: $g0"; echo "now: $g1"; exit 0
    fi
  fi
done
