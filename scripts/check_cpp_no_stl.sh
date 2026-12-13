#!/usr/bin/env bash
# Fail if any C++ source uses the standard library containers, strings, smart
# pointers or algorithms. The C++ ports are for practising RAII, templates and
# hand-written smart pointers, so those must come from lib/mine/, not std::.
#
# Checks cpp/ and any C++ files in lib/mine/. Two kinds of violation:
#   1. #include of a banned header
#   2. use of a banned std:: name, or `using namespace std`, even without the
#      include (e.g. <iostream> quietly provides std::string)
# Text after // on a line is ignored. Still allowed: <cstdio>, <cstdlib>,
# <cstring>, <cstdint>, <utility> (std::move, std::forward), <new>, <iostream>.
set -euo pipefail
cd "$(dirname "$0")/.."

BANNED_HEADERS='vector|string|map|unordered_map|memory|list|deque|set|algorithm|array|forward_list|queue|stack|unordered_set|string_view|optional|functional|numeric|span|ranges'
BANNED_NAMES='string|wstring|string_view|vector|map|multimap|unordered_map|unordered_multimap|set|multiset|unordered_set|unordered_multiset|list|forward_list|deque|array|queue|priority_queue|stack|unique_ptr|shared_ptr|weak_ptr|make_unique|make_shared|optional|function|span|sort|stable_sort|ranges'

files=$(find cpp lib/mine -type f \( -name '*.cpp' -o -name '*.hpp' -o -name '*.cc' -o -name '*.hh' \) 2>/dev/null | sort)
[[ -z "$files" ]] && exit 0

# shellcheck disable=SC2086
violations=$(awk -v hdr="$BANNED_HEADERS" -v names="$BANNED_NAMES" '
    {
        line = $0
        sub(/\/\/.*/, "", line)                 # drop // comments
        if (line ~ "^[[:space:]]*#[[:space:]]*include[[:space:]]*<(" hdr ")>")
            printf "%s:%d: banned header: %s\n", FILENAME, FNR, $0
        else if (line ~ "std[[:space:]]*::[[:space:]]*(" names ")([^A-Za-z0-9_]|$)")
            printf "%s:%d: banned std:: name: %s\n", FILENAME, FNR, $0
        else if (line ~ "using[[:space:]]+namespace[[:space:]]+std")
            printf "%s:%d: using namespace std: %s\n", FILENAME, FNR, $0
    }' $files)

if [[ -n "$violations" ]]; then
    echo "STL check failed: write your own versions in lib/mine/ instead." >&2
    echo "$violations" >&2
    exit 1
fi
