#!/usr/bin/env bash
# Appends one message to the board in the right format: "<UTC time> <from> → <to>: <message>".
#   say.sh lead builder "T3 PR #12 reviewed: approved, see comments"
# The board is the BOARD.md next to this script, or $AGENT_BOARD.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
board="${AGENT_BOARD:-$here/BOARD.md}"
[ $# -ge 3 ] || { echo 'usage: say.sh <from> <to> "<message>"' >&2; exit 2; }
from="$1"; to="$2"; shift 2
msg="$(printf '%s' "$*" | tr '\n' ' ')"
printf '%s %s → %s: %s\n' "$(date -u +%Y-%m-%dT%H:%MZ)" "$from" "$to" "$msg" >> "$board"
tail -1 "$board"
