/* A machine that only takes notes: every word written, in order. For the test of the loader. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../include/fnx_v4.h"
#include "../include/fnx_v4_map.h"

struct recorder {
  uint64_t sizes[3];            /* registers 18-20 */
  uint64_t no_memory;           /* bit c: core c has no memory */
  uint64_t errors;              /* what the register of the errors says */
  uint32_t odd_one;             /* 0, or 1 + an FPGA whose machine has another number of lanes; 17 + an FPGA: another register 21 */
  size_t n[8], cap[8];
  uint32_t *address[8];
  uint64_t *word[8];
  uint32_t resets;
  uint64_t lane;                /* register 21; 0: there is no lane */
};

/* not counted by memory.c: the machine is not the library */
void *__real_realloc(void *p, size_t n);
void __real_free(void *p);

static int put(void *x, uint32_t f, uint32_t a, const uint64_t *d, uint32_t n, char *err) {
  struct recorder *r = x;
  if (r->n[f] + n > r->cap[f]) {
    size_t cap = 2 * (r->n[f] + n);
    r->address[f] = __real_realloc(r->address[f], 4 * cap);
    r->word[f] = __real_realloc(r->word[f], 8 * cap);
    r->cap[f] = cap;
    if (!r->address[f] || !r->word[f]) return snprintf(err, FNX_TEXT, "no memory"), FNXRT_EMEMORY;
  }
  for (uint32_t i = 0; i < n; i++, r->n[f]++) {
    r->address[f][r->n[f]] = a + i;
    r->word[f][r->n[f]] = d[i];
  }
  return 0;
}
static int get(void *x, uint32_t f, uint32_t a, uint64_t *d, uint32_t n, char *err) {
  struct recorder *r = x;
  if (n != 1) return snprintf(err, FNX_TEXT, "read of %u words", n), FNXRT_EBACKEND;
  if (a >= 0x80000000u + V4_R_SIZES && a < 0x80000000u + V4_R_SIZES + 3) {
    *d = r->sizes[a - 0x80000000u - V4_R_SIZES];
    if (a == V4_MACHINE(V4_Z_REG, V4_R_SIZES + 1) && r->odd_one == f + 1) *d ^= 1;
  } else if (a == 0x80000000u + V4_R_LANE) *d = r->lane ^ (r->odd_one == f + 17);
  else if (a == 0x80000000u + V4_R_ERRORS) *d = r->errors;
  else if (!(a >> 31) && (a & 0xfffff) == ((uint32_t)V4_SP_CTL << 18 | V4_CTL_MEMORY)) *d = r->no_memory >> (a >> 20) & 1 ? 0 : r->sizes[0] >> 24 & 0xffff;
  else if (a >> 28 == (8 | V4_Z_DEPARTURES)) *d = 0;             /* no copy on its way */
  else return snprintf(err, FNX_TEXT, "read of %08x", a), FNXRT_EBACKEND;
  return 0;
}
static int nothing(void *x, uint32_t f, fnx_batch *b, int *got, char *err) { (void)x, (void)f, (void)b, (void)err; return *got = 0; }
static int no_credit(void *x, uint32_t f, uint16_t *lot, int *got, char *err) { (void)x, (void)f, (void)lot, (void)err; return *got = 0; }
static int fine(void *x, char *err) { (void)x, (void)err; return 0; }
static int reset(void *x, char *err) { (void)err; ((struct recorder *)x)->resets++; return 0; }
static uint64_t now(void *x) { (void)x; return 0; }
static void relax(void *x) { (void)x; }

void recorder_port(struct recorder *r, uint32_t fpgas, fnx_port *p) {
  *p = (fnx_port){.x = r, .fpgas = fpgas, .write = put, .read = get, .receive = nothing, .take_credit = no_credit, .flush = fine, .check = fine,
                  .reset = reset, .now = now, .relax = relax};
}
void recorder_free(struct recorder *r) {
  for (int f = 0; f < 8; f++) {
    __real_free(r->address[f]);
    __real_free(r->word[f]);
  }
  memset(r, 0, sizeof *r);
}
