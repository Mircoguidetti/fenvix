/* What the core of the host program asks of whoever talks to the machine (docs/rtl-fpga/runtime-host/PROGETTO-runtime.md §4).
 * A "backend" is one of these structures: the v4, road B, or the fake machine of the tests.
 *
 * The functions that return a code give 0 or an error, and in that case write their text in `err` (FNX_TEXT bytes, final zero included).
 * The errors: FNXRT_EUNSUITABLE, FNXRT_EBACKEND, FNXRT_ETIMEOUT, FNXRT_EMACHINE, FNXRT_EMEMORY (fnx_rt.h) and, only from program(),
 * FNXRT_EPROGRAM: the program violates the contract in the part that the backend checks. Any other number counts as FNXRT_EBACKEND.
 * After an error of a function that touches the machine the core wants a load.
 *
 * Addresses: the N1 port of an FPGA, the same in phase 3 and in the v4: core << 20 | space << 18 | place. */
#ifndef FNX_BACKEND_H
#define FNX_BACKEND_H
#include <stddef.h>
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif

#define FNX_TEXT 256
#define FNX_MAX_WORDS 32768u    /* most words in one read() or one write() */
#define FNX_SP_REG 0u           /* registers: 17 bits, {C, V} */
#define FNX_SP_MEM 1u           /* local memory: 16-bit words */
#define FNX_ADDRESS(core, space, place) ((uint32_t)(core) << 20 | (uint32_t)(space) << 18 | (uint32_t)(place))

struct fnx_json;                /* the parsed document (src/json.h) */
typedef struct { uint32_t fpga, address; } fnx_place;

/* A run of N Vcycles, from j0. The backend calls, until the end:
 *   group(n, k, val)           gives the inputs of cycle k: before doing it, in order, once only, k < j0 + N. In a reactive run
 *                              only after outputs(k - 1). In a run with held inputs never.
 *   outputs(n, k, val, word)   delivers the outputs of cycle k and the word of the conditions (0 if there are none): in order, once only,
 *                              for EVERY cycle done, even if no output arrives; val has only those that arrive.
 * If one of the two returns a number other than 0 the backend has broken these rules, and must leave with an error.
 * val: for each input, or output that arrives, in document order, (w + 31) / 32 words, the lowest first.
 * The run ends after N cycles, or after the first one in which word & mask is not 0. */
typedef struct {
  uint64_t j0;
  uint32_t N;
  uint16_t mask;
  int held;                     /* 1: held inputs, those of the last held_inputs() */
  int reactive;
  void *n;
  int (*group)(void *n, uint64_t k, uint32_t *val);
  int (*outputs)(void *n, uint64_t k, const uint32_t *val, uint32_t word);
} fnx_run;

typedef struct {
  void *x;                      /* the first argument of all of them */
  /* at opening: the document, already checked by the core for its own part, and the instructions. Valid until closing */
  int (*program)(void *x, const struct fnx_json *doc, const uint64_t *instructions, size_t n, char *err);
  /* what the backend has to say that is not an error, one line each. May be missing, or return NULL */
  const char *(*warnings)(void *x);
  /* everything; then the cycle is 0. It does not have to know about images (isa 104, 105): the memories may stay at 0, right after the core writes `immagini` with
   * write() and puts the derived registers right */
  int (*load)(void *x, char *err);
  int (*read)(void *x, uint32_t fpga, uint32_t a, uint32_t *d, uint32_t n, char *err);    /* n words in a row, with the engine stopped */
  int (*write)(void *x, uint32_t fpga, uint32_t a, const uint32_t *d, uint32_t n, char *err);
  int (*write_cycle)(void *x, uint64_t j, char *err);
  int (*held_inputs)(void *x, const uint32_t *val, char *err);
  int (*run)(void *x, const fnx_run *c, uint32_t *done, char *err);

  /* three questions about where things are; they do not touch the machine. If they are missing the simple case holds */
  /* the physical register of `r` in cycle k. If missing: r */
  uint32_t (*place)(void *x, uint32_t fpga, uint32_t core, uint32_t r, uint64_t k);
  /* the places outside the registers that in cycle k hold word q of register number `reg` (in document order): writes at most
   * `max` of them in `out` and returns how many there are. If missing: none */
  size_t (*outside)(void *x, uint32_t reg, uint32_t q, uint64_t k, fnx_place *out, size_t max);
  /* 1 if output number `output` arrives during the run. If missing: all of them */
  int (*arrives)(void *x, uint32_t output);

  /* isa 5 and 105 only, once, right before program(): the words of the lane (NAME.fnxc.bin, corsia-v4/CORSIA-v4.md §7), n of them, each one two numbers of 64 bits,
   * the low half first. Valid as long as the instructions. If missing: a program with the lane is refused as not suitable */
  int (*lane)(void *x, const uint64_t *words, size_t n, char *err);
} fnx_backend;

#ifdef __cplusplus
}
#endif
#endif
