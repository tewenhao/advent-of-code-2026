# lib/mine: code I write myself

Everything here is exam practice, so none of it is borrowed or generated.
The borrowed plumbing lives one level up: `lib/aoc.h` (read_file, split_lines,
min-heap, die) and `lib/stb_ds.h` (hash maps, dynamic arrays).

## How the build uses this folder

- Every `lib/mine/*.c` is compiled and linked into **every** C day automatically;
  every `lib/mine/*.cpp` into every C++ port. No Makefile edits needed.
  - So each file must compile cleanly on its own, and must not define `main`.
  - Keep half-finished files out of this folder (or rename them, e.g. `arena.c.wip`),
    otherwise every day's build breaks.
- Include headers as `#include "arena.h"`, **not** `"mine/arena.h"`.
  The Makefile treats `lib/` as a system directory (so stb_ds doesn't drown you
  in `-Wconversion` warnings); the `"mine/..."` path would silence warnings in
  your own code too.
- If a file here uses `aoc.h` or `stb_ds.h`, include them **without**
  `AOC_IMPLEMENTATION` / `STB_DS_IMPLEMENTATION`: each day's `main.c` already
  provides the implementations.
- C++ versions (for the ports in `cpp/`) go here as `.hpp` / `.cpp`. They are
  also covered by `scripts/check_cpp_no_stl.sh`.

## What goes here

| File | What it is | Exam link |
|---|---|---|
| `arena.c` / `arena.h` | Arena allocator. Each allocation is surrounded by 16-byte guard regions; freeing checks the guards and reports any that were overwritten. | Tripos 2023 P4 Q5(b) |
| `strbuf.c` / `strbuf.h` | Growable `char` buffer, with my own `realloc` growth policy. | 2026 P4 Q6 |
| `grid.c` / `grid.h` | Flat `char *` grid indexed as `y * w + x`, with bounds-checked access. | (AoC staple) |
| `bitset.c` / `bitset.h` | Bitset for visited sets and colour masks. | 2023 Q5, 2025 Q5 |
| `ilist.h` | Intrusive doubly linked list (the node lives inside the struct). | 2026 Q5(b) |

**Not here:** tagged unions for instruction types (2026 Q5(a)). Those are
written per day, inside that day's `main.c`, because each puzzle's instruction
set is different.
