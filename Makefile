# Advent of Code 2026: C (and later C++) practice for Part IB "Programming in C and C++"
#
#   make new DAY=05        create c/day05/ (if missing) and download its input
#   make run DAY=05        build (debug + sanitizers) and run on inputs/day05.txt
#   make test DAY=05       ... on inputs/day05.example.txt
#   make help              everything else
#
# DAY accepts 5 or 05 and defaults to today's puzzle (AoC unlocks at midnight US Eastern).
# MODE=debug (default, -O0 + ASan/UBSan) or MODE=release (-O2, no sanitizers).

YEAR      := 2026
ALL_DAYS  := 01 02 03 04 05 06 07 08 09 10 11 12

DAY       ?= $(shell TZ=America/New_York date +%d)
DAYNUM    := $(shell expr '$(DAY)' + 0 2>/dev/null)
NN        := $(if $(DAYNUM),$(shell printf '%02d' '$(DAYNUM)'))
MODE      ?= debug

# Make's built-in default for CC/CXX is cc/c++; the spec asks for gcc/g++.
# (On macOS both are Apple clang. Real gcc: make ... CC=gcc-16 CXX=g++-16)
ifeq ($(origin CC),default)
CC  := gcc
endif
ifeq ($(origin CXX),default)
CXX := g++
endif

WARN := -Wall -Wextra -Wpedantic -Wshadow -Wconversion
ifeq ($(MODE),debug)
OPT  := -g -O0 -fsanitize=address,undefined
else ifeq ($(MODE),release)
OPT  := -O2
else ifeq ($(MODE),leaks)
OPT  := -g -O0
else
$(error MODE must be debug or release, got '$(MODE)')
endif

# -isystem lib: vendored headers (stb_ds.h, aoc.h) don't spam -Wconversion warnings.
# -iquote lib/mine: your own headers keep full warnings. Include them as "arena.h",
#   NOT "mine/arena.h" (that path goes through -isystem and hides their warnings).
INCLUDES := -isystem lib -iquote lib/mine
CFLAGS   := -std=c11   $(WARN) $(OPT) $(INCLUDES)
CXXFLAGS := -std=c++20 $(WARN) $(OPT) $(INCLUDES)

MINE_C   := $(wildcard lib/mine/*.c)
MINE_CPP := $(wildcard lib/mine/*.cpp)
MINE_H   := $(wildcard lib/mine/*.h lib/mine/*.hpp)
LIB_H    := lib/aoc.h lib/stb_ds.h

OUT      := build/$(MODE)
INPUT    ?= inputs/day$(NN).txt
EXAMPLE  := inputs/day$(NN).example.txt

C_DAYS   := $(sort $(patsubst c/day%/main.c,%,$(wildcard c/day*/main.c)))
CPP_DAYS := $(sort $(patsubst cpp/day%/main.cpp,%,$(shell find cpp -name main.cpp -size +0 2>/dev/null)))

.PHONY: help new fetch run test leaks run-cpp test-cpp all open clean \
        check-stl check-day check-c check-cpp $(addprefix day,$(ALL_DAYS)) $(addprefix cpp,$(ALL_DAYS))

help: ## List targets
	@echo "Usage: make <target> [DAY=NN] [MODE=debug|release]   (DAY defaults to today: $(or $(NN),?))"
	@printf "  \033[36m%-10s\033[0m %s\n" dayNN "Build c/dayNN, e.g. make day05" cppNN "Build cpp/dayNN (runs check-stl first)"
	@grep -E '^[a-zA-Z0-9-]+:.*## ' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*## "} {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

# ---- C ----------------------------------------------------------------------

$(addprefix day,$(ALL_DAYS)): day%: $(OUT)/day%

run: check-c $(OUT)/day$(NN) ## Build and run on inputs/dayNN.txt (INPUT=file overrides)
	@./$(OUT)/day$(NN) $(INPUT)

test: check-c $(OUT)/day$(NN) ## Build and run on inputs/dayNN.example.txt
	@[ -s $(EXAMPLE) ] || { echo "error: $(EXAMPLE) is empty or missing; paste the puzzle's example into it"; exit 1; }
	@./$(OUT)/day$(NN) $(EXAMPLE)

leaks: check-c ## Leak check with macOS leaks(1) (separate build, no ASan)
	@command -v leaks >/dev/null || { echo "leaks(1) not found: on Linux, MODE=debug already checks leaks via ASan"; exit 1; }
	@$(MAKE) --no-print-directory MODE=leaks DAY=$(NN) build/leaks/day$(NN)
	@echo "--- leaks --atExit (exit status 1 means leaks were found)"
	@leaks --atExit -- ./build/leaks/day$(NN) $(INPUT)

$(OUT)/day%: c/day%/main.c $(MINE_C) $(MINE_H) $(LIB_H)
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) -o $@ $< $(MINE_C)

# ---- C++ --------------------------------------------------------------------

$(addprefix cpp,$(ALL_DAYS)): cpp%: $(OUT)/cpp%

run-cpp: check-cpp $(OUT)/cpp$(NN) ## Build and run the C++ port on inputs/dayNN.txt
	@./$(OUT)/cpp$(NN) $(INPUT)

test-cpp: check-cpp $(OUT)/cpp$(NN) ## Build and run the C++ port on the example
	@./$(OUT)/cpp$(NN) $(EXAMPLE)

check-stl: ## Fail if C++ code uses the standard library containers/algorithms
	@scripts/check_cpp_no_stl.sh

$(OUT)/cpp%: cpp/day%/main.cpp $(MINE_CPP) $(MINE_H) $(LIB_H) | check-stl
	@[ -s $< ] || { echo "error: $< is empty, nothing to build yet"; exit 1; }
	@mkdir -p $(@D)
	$(CXX) $(CXXFLAGS) -o $@ $< $(MINE_CPP)

# ---- Workflow ---------------------------------------------------------------

new: check-day ## Create c/dayNN + cpp/dayNN (if missing), example file, and fetch input
	@mkdir -p c/day$(NN) cpp/day$(NN) inputs
	@if [ -e c/day$(NN)/main.c ]; then echo "c/day$(NN)/main.c already exists, leaving it alone"; \
	else sed -e 's/{{NN}}/$(NN)/g' -e 's/{{N}}/$(DAYNUM)/g' c/template.c > c/day$(NN)/main.c && echo "created c/day$(NN)/main.c"; fi
	@[ -e cpp/day$(NN)/main.cpp ] || touch cpp/day$(NN)/main.cpp
	@[ -e $(EXAMPLE) ] || { touch $(EXAMPLE); echo "created empty $(EXAMPLE): paste the example into it"; }
	@scripts/fetch.sh $(NN)

fetch: check-day ## Download inputs/dayNN.txt (skips if already there)
	@scripts/fetch.sh $(NN)

all: $(addprefix $(OUT)/day,$(C_DAYS)) $(addprefix $(OUT)/cpp,$(CPP_DAYS)) ## Build every day (non-empty C++ ports too)

open: check-day ## Open the puzzle page
	@open https://adventofcode.com/$(YEAR)/day/$(DAYNUM)

clean: ## Delete build/
	rm -rf build

check-day:
	@[ -n "$(NN)" ] || { echo "error: DAY must be a number, got '$(DAY)'"; exit 1; }
	@case " $(ALL_DAYS) " in *" $(NN) "*) ;; *) echo "error: DAY must be 01-12, got '$(DAY)' (pass DAY=NN)"; exit 1;; esac

check-c: check-day
	@[ -f c/day$(NN)/main.c ] || { echo "error: c/day$(NN)/main.c missing; run: make new DAY=$(NN)"; exit 1; }

check-cpp: check-day
	@[ -s cpp/day$(NN)/main.cpp ] || { echo "error: cpp/day$(NN)/main.cpp is empty; write the C++ port first"; exit 1; }
