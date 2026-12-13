/* Day {{NN}}: https://adventofcode.com/2026/day/{{N}}
 *
 *   make run DAY={{NN}}                      real input (inputs/day{{NN}}.txt)
 *   make test DAY={{NN}}                     example (inputs/day{{NN}}.example.txt)
 *   ./build/debug/day{{NN}} path/to/input    any file
 */
#define AOC_IMPLEMENTATION
#include "aoc.h"
#define STB_DS_IMPLEMENTATION
#include "stb_ds.h"

#include <stdio.h>
#include <stdlib.h>
#include <time.h>

/* For answers that overflow i64. __extension__ keeps -Wpedantic quiet.
 * printf can't print it: write your own print_i128() if you need one. */
__extension__ typedef __int128 i128;

/* ---- Parsed input ------------------------------------------------------
 * Design this per day. Pointers into `lines` are fine: main() keeps the
 * file buffer and the lines array alive until after free_input().
 */
typedef struct {
    char **lines;   /* TODO: replace with the real shape of today's input */
    size_t n;
} Input;

static Input parse(char **lines, size_t n) {
    Input in = {0};
    in.lines = lines;   /* TODO: parse */
    in.n = n;
    return in;
}

static void free_input(Input *in) {
    /* TODO: free whatever parse() allocated, e.g. arrfree(in->nums); */
    (void)in;
}

/* ---- Solutions --------------------------------------------------------- */

static i64 part1(const Input *in) {
    (void)in;
    return 0; /* TODO */
}

static i64 part2(const Input *in) {
    (void)in;
    return 0; /* TODO */
}

/* ---- Runner: you shouldn't need to touch this --------------------------- */

static double now_ms(void) {
    struct timespec ts;
    timespec_get(&ts, TIME_UTC);
    return (double)ts.tv_sec * 1e3 + (double)ts.tv_nsec / 1e6;
}

int main(int argc, char **argv) {
    const char *path = argc > 1 ? argv[1] : "inputs/day{{NN}}.txt";

    size_t len, n;
    char *buf = read_file(path, &len);  /* dies with a message on failure */
    char **lines = split_lines(buf, &n);

    double t0 = now_ms();
    Input in = parse(lines, n);
    double t1 = now_ms();
    i64 a = part1(&in);
    double t2 = now_ms();
    i64 b = part2(&in);
    double t3 = now_ms();

    printf("Day {{NN}} (%s, %zu lines)\n", path, n);
    printf("  parse  %22s  %9.3f ms\n", "", t1 - t0);
    printf("  part1  %22lld  %9.3f ms\n", (long long)a, t2 - t1);
    printf("  part2  %22lld  %9.3f ms\n", (long long)b, t3 - t2);

    free_input(&in);
    free(lines);
    free(buf);
    return 0;
}
