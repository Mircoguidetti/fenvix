/* What the host program asks of whoever carries its words to the machines: src/cl.c on the real CL, machines/ in the tests.
 *
 * The functions that return a code give 0 (FNXRT_OK) or an error of fnx_rt.h, with its text in `err` (FNX_TEXT bytes, final zero
 * included). FPGA numbers go from 0 to fpgas - 1. No function waits for the other side, except read, write and reset. */
#ifndef FNX_PORT_H
#define FNX_PORT_H
#include <stddef.h>
#include <stdint.h>
#include "../../runtime-host/include/fnx_rt.h"
#ifdef __cplusplus
extern "C" {
#endif

typedef struct {                /* a batch, as it travels */
  uint16_t lot, run;            /* from the host the number for the receiver, to the host the number in the program */
  uint32_t k, lines;            /* cycle, low 32 bits; lines of 64 bytes, 1-255 */
  uint16_t d[255 * 32];
} fnx_batch;

#define FNX_REREADS_UNKNOWN UINT64_MAX  /* a card has not answered when it was being counted */
typedef struct {
  void *x;                      /* the first argument of all of them */
  uint32_t fpgas;               /* those that are open: a program may use fewer */
  /* n 64-bit words from address a (fnx_v4_map.h), all inside one space or zone, with the engine stopped or on the registers */
  int (*write)(void *x, uint32_t fpga, uint32_t a, const uint64_t *d, uint32_t n, char *err);
  /* a machine that does not answer is an error: never words that it has not given */
  int (*read)(void *x, uint32_t fpga, uint32_t a, uint64_t *d, uint32_t n, char *err);
  /* *gone = 0: there is no room now, try again later */
  int (*send)(void *x, uint32_t fpga, const fnx_batch *b, int *gone, char *err);
  int (*receive)(void *x, uint32_t fpga, fnx_batch *b, int *got, char *err);
  /* credits: `lot` is the number for whoever sent that batch */
  int (*give_back)(void *x, uint32_t fpga, uint16_t lot, char *err);
  int (*take_credit)(void *x, uint32_t fpga, uint16_t *lot, int *got, char *err);
  int (*flush)(void *x, char *err);             /* the credits that no batch has carried start now */
  int (*check)(void *x, char *err);             /* 0 if the transport has no error to tell */
  int (*reset)(void *x, char *err);             /* machines and transport as just turned on: no batch, no credit, no error, no program */
  uint64_t (*now)(void *x);                     /* nanoseconds */
  void (*relax)(void *x);                       /* nothing to do for a moment */
  /* messages of the exchange read again because they were not good (SCAMBIO.md §7), or FNX_REREADS_UNKNOWN */
  int (*rereads)(void *x, uint64_t *n, char *err);
} fnx_port;

#ifdef __cplusplus
}
#endif
#endif
