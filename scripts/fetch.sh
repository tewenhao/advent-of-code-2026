#!/usr/bin/env bash
# Download the puzzle input for one day into inputs/dayNN.txt.
#
#   scripts/fetch.sh NN        (5 and 05 both work)
#
# Session cookie: ~/.config/aoc/session (outside the repo, so it can't be committed).
# Polite by design: never re-downloads an existing input, refuses days that
# haven't unlocked, and never saves an error page as if it were your input.
set -euo pipefail

YEAR=2026
LAST_DAY=12
COOKIE_FILE="$HOME/.config/aoc/session"
# AoC asks automated tools to identify themselves. Placeholder: edit if the repo moves.
USER_AGENT="github.com/tewenhao/advent-of-code-2026 via scripts/fetch.sh (curl)"

arg="${1:?usage: $0 DAY}"
[[ "$arg" =~ ^[0-9]+$ ]] || { echo "error: DAY must be a number, got '$arg'" >&2; exit 1; }
day=$((10#$arg))
nn=$(printf '%02d' "$day")

if (( day < 1 || day > LAST_DAY )); then
    echo "error: DAY must be 1-$LAST_DAY, got $arg" >&2
    exit 1
fi

out="inputs/day${nn}.txt"
if [[ -s "$out" ]]; then
    echo "$out already exists, not downloading again"
    exit 0
fi

# Puzzles unlock at midnight US Eastern.
today=$(TZ=America/New_York date +%Y%m%d)
unlock=$(printf '%d12%02d' "$YEAR" "$day")
if (( today < unlock )); then
    echo "error: day $day hasn't unlocked yet (midnight US Eastern on Dec $day)" >&2
    exit 1
fi

if [[ ! -s "$COOKIE_FILE" ]]; then
    cat >&2 <<EOF
error: no session cookie at $COOKIE_FILE
Log in to adventofcode.com, copy the "session" cookie value from your browser's
dev tools (Application/Storage > Cookies), then:
  mkdir -p ~/.config/aoc && pbpaste > ~/.config/aoc/session && chmod 600 ~/.config/aoc/session
EOF
    exit 1
fi
session=$(tr -d '[:space:]' < "$COOKIE_FILE")

mkdir -p inputs
tmp=$(mktemp "inputs/.day${nn}.XXXXXX")
trap 'rm -f "$tmp"' EXIT

# Cookie goes to curl on stdin, so it never shows up in `ps`.
status=$(printf 'header = "Cookie: session=%s"\n' "$session" |
    curl --silent --show-error --config - \
        --user-agent "$USER_AGENT" \
        --output "$tmp" --write-out '%{http_code}' \
        "https://adventofcode.com/${YEAR}/day/${day}/input")

if [[ "$status" != 200 ]]; then
    echo "error: HTTP $status from adventofcode.com (nothing saved):" >&2
    head -c 300 "$tmp" >&2; echo >&2
    if [[ "$status" == 400 || "$status" == 500 ]]; then
        echo "Your session cookie is probably expired: copy a fresh one into $COOKIE_FILE" >&2
    fi
    exit 1
fi

mv "$tmp" "$out"
trap - EXIT
echo "saved $out ($(wc -l < "$out" | tr -d ' ') lines)"
