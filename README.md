# advent-of-code-2026
advent of code 2026! gonna try to do it in C to practice for my exams
(Part IB "Programming in C and C++"), with C++ ports later.

## One-time setup

Save your AoC session cookie (browser dev tools > Application/Storage > Cookies >
`session` on adventofcode.com). It lives outside the repo, so it can't be committed:

```sh
mkdir -p ~/.config/aoc
pbpaste > ~/.config/aoc/session      # after copying the cookie value
chmod 600 ~/.config/aoc/session
```

## Each day

```sh
make new DAY=05      # create c/day05/ if missing, empty example file, download input
make open DAY=05     # open the puzzle page
# paste the example into inputs/day05.example.txt
# write Input / parse / free_input / part1 / part2 in c/day05/main.c
make test DAY=05     # run on the example   (debug build: ASan + UBSan)
make run DAY=05      # run on the real input
make leaks DAY=05    # check for memory leaks (macOS)
```

`DAY` takes `5` or `05`, and defaults to today's puzzle.

## Targets

| Command | What it does |
|---|---|
| `make day05` | Build `c/day05` (`build/debug/day05`) |
| `make run DAY=05` | Build and run on `inputs/day05.txt` (`INPUT=file` to use another) |
| `make test DAY=05` | Build and run on `inputs/day05.example.txt` |
| `make leaks DAY=05` | Build without sanitizers, run under macOS `leaks --atExit` |
| `make new DAY=05` | Create the day from `c/template.c` (never overwrites) and fetch input |
| `make fetch DAY=05` | Only download the input (skips if already there) |
| `make cpp05` / `make run-cpp DAY=05` / `make test-cpp DAY=05` | Same for the C++ port in `cpp/day05/main.cpp` |
| `make check-stl` | Fail if C++ code uses STL containers, strings, smart pointers or algorithms |
| `make all` | Build every C day and every non-empty C++ port |
| `make open DAY=05` | Open the puzzle page |
| `make clean` | Delete `build/` |

Add `MODE=release` to any build for `-O2` without sanitizers (binaries go to
`build/release/`, so switching modes never runs a stale binary).
Add `CC=gcc-16 CXX=g++-16` for real GCC; on macOS, plain `gcc` is Apple clang.

## Layout

```
lib/aoc.h          borrowed: read_file, split_lines, min-heap, die   (single header)
lib/stb_ds.h       borrowed: hash maps + dynamic arrays (pinned commit at top)
lib/mine/          my own data structures, auto-linked into every day (see its README)
c/template.c       template for new days
c/dayNN/main.c     one translation unit per day
cpp/dayNN/main.cpp C++ ports (no STL: enforced by scripts/check_cpp_no_stl.sh)
inputs/            puzzle inputs + examples (gitignored)
build/<mode>/      binaries (gitignored)
scripts/fetch.sh   input downloader
```
