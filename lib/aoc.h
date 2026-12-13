/* aoc.h - boring plumbing for Advent of Code in C.
 *
 * Contains only the parts the Tripos does not test:
 *   - slurping the input file
 *   - splitting it into lines (in place, no copies)
 *   - a binary min-heap for Dijkstra / best-first search
 *   - a die() helper
 *
 * For hash maps and dynamic arrays, use stb_ds.h:
 *   https://github.com/nothings/stb/blob/master/stb_ds.h
 *   In ONE .c file:  #define STB_DS_IMPLEMENTATION
 *                    #include "stb_ds.h"
 *
 * Usage: #define AOC_IMPLEMENTATION in one .c file before including.
 */
#ifndef AOC_H
#define AOC_H

#include <stddef.h>
#include <stdint.h>

typedef int64_t i64;
typedef uint64_t u64;

_Noreturn void die(const char *fmt, ...);

/* Read the whole file into a NUL-terminated heap buffer. Caller frees. */
char *read_file(const char *path, size_t *len_out);

/* Split buf into lines in place ('\n' -> '\0'). Strips a trailing '\r'.
 * Returns a malloc'd array of pointers into buf; caller frees the array
 * (not the strings). A trailing empty line is dropped. */
char **split_lines(char *buf, size_t *n_out);

/* Min-heap keyed on i64 priority, carrying an i64 payload
 * (pack a grid index, a node id, or (x,y) into it). */
typedef struct { i64 prio, val; } heap_item;
typedef struct { heap_item *a; size_t n, cap; } heap;

void heap_push(heap *h, i64 prio, i64 val);
heap_item heap_pop(heap *h);              /* dies if empty */
static inline int heap_empty(const heap *h) { return h->n == 0; }
void heap_free(heap *h);

#endif /* AOC_H */

#ifdef AOC_IMPLEMENTATION
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

_Noreturn void die(const char *fmt, ...) {
    va_list ap;
    va_start(ap, fmt);
    vfprintf(stderr, fmt, ap);
    va_end(ap);
    fputc('\n', stderr);
    exit(1);
}

char *read_file(const char *path, size_t *len_out) {
    FILE *f = fopen(path, "rb");
    if (!f) die("cannot open %s", path);
    if (fseek(f, 0, SEEK_END) != 0) die("seek failed");
    long sz = ftell(f);
    if (sz < 0) die("ftell failed");
    rewind(f);
    char *buf = malloc((size_t)sz + 1);
    if (!buf) die("out of memory");
    size_t got = fread(buf, 1, (size_t)sz, f);
    fclose(f);
    buf[got] = '\0';
    if (len_out) *len_out = got;
    return buf;
}

char **split_lines(char *buf, size_t *n_out) {
    size_t cap = 64, n = 0;
    char **lines = malloc(cap * sizeof *lines);
    if (!lines) die("out of memory");
    char *p = buf;
    while (*p) {
        if (n == cap) {
            cap *= 2;
            char **tmp = realloc(lines, cap * sizeof *lines);
            if (!tmp) die("out of memory");
            lines = tmp;
        }
        lines[n++] = p;
        char *nl = strchr(p, '\n');
        if (!nl) break;
        *nl = '\0';
        if (nl > p && nl[-1] == '\r') nl[-1] = '\0';
        p = nl + 1;
    }
    *n_out = n;
    return lines;
}

static void heap_swap(heap_item *a, heap_item *b) {
    heap_item t = *a; *a = *b; *b = t;
}

void heap_push(heap *h, i64 prio, i64 val) {
    if (h->n == h->cap) {
        h->cap = h->cap ? h->cap * 2 : 64;
        heap_item *tmp = realloc(h->a, h->cap * sizeof *h->a);
        if (!tmp) die("out of memory");
        h->a = tmp;
    }
    size_t i = h->n++;
    h->a[i] = (heap_item){prio, val};
    while (i > 0) {
        size_t parent = (i - 1) / 2;
        if (h->a[parent].prio <= h->a[i].prio) break;
        heap_swap(&h->a[parent], &h->a[i]);
        i = parent;
    }
}

heap_item heap_pop(heap *h) {
    if (h->n == 0) die("heap_pop on empty heap");
    heap_item top = h->a[0];
    h->a[0] = h->a[--h->n];
    size_t i = 0;
    for (;;) {
        size_t l = 2 * i + 1, r = l + 1, m = i;
        if (l < h->n && h->a[l].prio < h->a[m].prio) m = l;
        if (r < h->n && h->a[r].prio < h->a[m].prio) m = r;
        if (m == i) break;
        heap_swap(&h->a[i], &h->a[m]);
        i = m;
    }
    return top;
}

void heap_free(heap *h) {
    free(h->a);
    h->a = NULL;
    h->n = h->cap = 0;
}
#endif /* AOC_IMPLEMENTATION */
