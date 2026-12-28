/* Core of the host program (docs/rtl-fpga/runtime-host/PROGETTO-runtime.md): reads an ISA v4 program (V = 1; `isa` 4, 5 with the fast lane; 104 and 105 the same with images), reads and writes the
 * state by name, takes and restores snapshots, runs the machine with a test bench.
 *
 * Every function that returns `int` gives FNXRT_OK (0) or an error code; fnxrt_error gives the text. Nothing is ever printed.
 * An open library is used by one thread at a time; several libraries open together do not see each other.
 *
 * Values: 32-bit words, the first is the lowest, (width + 31) / 32 words. A bit set above the width is an error.
 *
 * Conditions:
 *   must load      after opening, after fnxrt_image, and after an error of the backend or of the machine: fnxrt_load is needed
 *   good           everything can be done
 *   must restore   after an error of the bench with the machine already started: fnxrt_load or fnxrt_restore is needed
 * The functions marked [G] want the good condition; otherwise they return FNXRT_ESTATE and change nothing. */
#ifndef FNX_RT_H
#define FNX_RT_H
#include <stddef.h>
#include <stdint.h>
#include "fnx_backend.h"
#ifdef __cplusplus
extern "C" {
#endif

enum {
  FNXRT_OK = 0,
  FNXRT_EARGUMENT,              /* the caller gave something wrong; nothing has changed */
  FNXRT_EPROGRAM,               /* the program violates the contract */
  FNXRT_EUNSUITABLE,            /* the program is valid, but this library or this machine cannot handle it */
  FNXRT_ESTATE,                 /* not possible now; nothing has changed */
  FNXRT_EBACKEND,               /* a backend function failed or did not follow its rules */
  FNXRT_ETIMEOUT,               /* the machine no longer moves (the backend says so) */
  FNXRT_EMACHINE,               /* the machine reports an error or gives an impossible value */
  FNXRT_EBENCH,                 /* a bench function returned an error, or an input is too wide */
  FNXRT_EFILE,                  /* a file that cannot be read or written, is corrupt, or is a snapshot of another program */
  FNXRT_EMEMORY                 /* host memory exhausted */
};

typedef struct fnxrt fnxrt;

/* ---- program ---- */
/* reads PROGRAM.fnxp.json and PROGRAM.fnxp.bin (ISA v4 §8), and with `isa` 5 or 105 PROGRAM.fnxc.bin (CORSIA-v4.md §7); `backend` is copied. After an error *rt still exists, only to read the
 * text, and must be closed; it is NULL only if there is no memory even for that. */
int fnxrt_open(fnxrt **rt, const char *program, const fnx_backend *backend);
/* from inside a bench function it does nothing */
void fnxrt_close(fnxrt *rt);
/* the text of the last error, "" if there has been none */
const char *fnxrt_error(const fnxrt *rt);
/* what is not an error but must be said, one line each; "" if there is nothing */
const char *fnxrt_warnings(const fnxrt *rt);
/* loads everything, first contents of the memories included, and starts again from cycle 0. Empties the queue of groups and forgets the held inputs */
int fnxrt_load(fnxrt *rt);
/* Other first contents for memory `h`, without compiling again: `n` entries from 0, the rest is 0. They take the place of those of the program for every
 * fnxrt_load from here on, and the condition becomes "must load". Only a memory that the program declares `loadable` (ISA §8), in a program with images
 * (isa 104 or 105). The library reads no image files: fase1/fnxir/images.py does, with the format that is in `immagini`.
 * If another memory starts from the same file it keeps its contents: fnxrt_warnings says which ones, from fnxrt_open on */
int fnxrt_image(fnxrt *rt, int h, uint32_t n, const uint32_t *val);
/* chip cycles done so far, that is the number of the next one. Meaningful only in the good condition and outside a run */
uint64_t fnxrt_cycle(const fnxrt *rt);

enum { FNXRT_CHUNK = 0 };       /* most cycles in a single run of the machine, from 1 to 2^32 - 1. Default: 65,536 if the bench has a
                                 * function, 2^32 - 1 if not; once set, it holds for both */
int fnxrt_set(fnxrt *rt, int what, uint64_t value);

/* ---- names: usable in every condition, and from the bench ---- */
enum { FNXRT_STATE = 0, FNXRT_INPUT = 1, FNXRT_OUTPUT = 2 };                       /* scopes: each one has its own names */
enum { FNXRT_REGISTER, FNXRT_PART, FNXRT_MEMORY, FNXRT_PORT_IN, FNXRT_PORT_OUT };
#define FNXRT_NO_PLACE ((size_t)-1)
typedef struct {
  const char *name;             /* valid until closing */
  int scope, type;              /* FNXRT_PART: a chip register that lives inside another one (`pacchi` of ISA §8) */
  uint32_t width;               /* bits of a value */
  uint32_t depth;               /* entries of a memory; 1 for the others */
  size_t place;                 /* inputs and outputs: first word in the bench data. FNXRT_NO_PLACE for the others and for an output
                                 * that does not arrive during a run: it can only be read with the engine stopped */
  int derived;                  /* 1: register added by the compiler: it recomputes by itself and cannot be deposited. Also for a part of it */
} fnxrt_info_t;
int fnxrt_count(const fnxrt *rt);                                                  /* the numbers go from 0 to count - 1 */
int fnxrt_find(const fnxrt *rt, int scope, const char *name);                      /* -1 if it is not there */
int fnxrt_info(const fnxrt *rt, int h, fnxrt_info_t *i);                           /* a wrong number leaves no text */
int fnxrt_condition(const fnxrt *rt, const char *name);                            /* bit of the mask, -1 if it is not there */
size_t fnxrt_input_words(const fnxrt *rt);                                         /* how many words the bench data have */
size_t fnxrt_output_words(const fnxrt *rt);

/* ---- state, with the engine stopped ---- */
/* [G] registers, parts, memories (`n` entries from `entry`) and outputs of the last cycle done (at cycle 0 there are none:
 * FNXRT_ESTATE). For what is not a memory entry = 0 and n = 1 */
int fnxrt_read(fnxrt *rt, int h, uint32_t entry, uint32_t n, uint32_t *val);
typedef struct { int h; uint32_t entry, n; const uint32_t *val; } fnxrt_dep;
/* [G] writes registers, parts and memory entries, in order, then recomputes the derived registers. Checks everything first. Of the memories only those
 * that the program declares `loadable`: of the others nobody vouches that no value worked out from their contents is left behind (ISA §8) */
int fnxrt_deposit(fnxrt *rt, const fnxrt_dep *d, size_t n);

/* ---- run ---- */
/* [G] value of an input for the runs with held inputs. It stays until a load, a restore, or a streaming or reactive run */
int fnxrt_set_input(fnxrt *rt, int h, const uint32_t *val);

/* The bench functions return 0, or a different number if there is an error. Inside them, only the names of the library can be used. */
typedef struct {
  void *x;
  /* gives the inputs of cycle k, all of them; `val` arrives as 0. Called once per cycle, in order, also for cycles that the run then
   * does not do: those groups stay queued for the next run. NULL: held inputs */
  int (*inputs)(void *x, uint64_t k, uint32_t *val);
  /* receives the outputs of cycle k. Called once per cycle done, in order. May be NULL */
  int (*outputs)(void *x, uint64_t k, const uint32_t *val);
  int reactive;                 /* 1: inputs(k) is called only after outputs(k - 1) */
} fnxrt_bench;
typedef struct {
  uint64_t done;                /* cycles done by this call; with a bench error, the good ones */
  int stopped;                  /* 1: it stopped because of the mask */
  int word;                     /* conditions true in the last of those cycles; -1 if the program has none or if done = 0 */
} fnxrt_outcome;
/* [G] n cycles, or fewer if a condition of the mask is true: then the last cycle done is the one in which it was true. `bench` NULL:
 * held inputs and no output delivered. `outcome` may be NULL.
 * Bench error at cycle k (FNXRT_EBENCH): it counts only if the machine reaches k. If k is the first cycle of a run or of a chunk the
 * machine does not start and the condition stays good: on a retry, k is asked for again. Otherwise the condition is "must restore". An
 * error of the outputs always makes it "must restore". The full rules: PROGETTO-runtime.md §3. */
int fnxrt_run(fnxrt *rt, uint64_t n, uint16_t mask, const fnxrt_bench *bench, fnxrt_outcome *outcome);
size_t fnxrt_queued_groups(const fnxrt *rt);                                       /* a queued bench error counts as 1 */
int fnxrt_drop_groups(fnxrt *rt);                                                  /* [G] then the bench starts again from the machine's cycle */

/* ---- snapshot ---- */
typedef struct fnxrt_snap fnxrt_snap;
/* [G] registers, outputs and memories, cycle number and queued groups. It does not have the held inputs or the memory of the bench: the
 * caller puts that back, as it was at the moment of the snapshot */
int fnxrt_snapshot(fnxrt *rt, fnxrt_snap **snap);
int fnxrt_restore(fnxrt *rt, const fnxrt_snap *snap);                              /* in the good or must-restore condition */
uint64_t fnxrt_snap_cycle(const fnxrt_snap *snap);
int fnxrt_snap_save(fnxrt *rt, const fnxrt_snap *snap, const char *file);          /* in every condition, but not from the bench. Goes through `file`.tmp */
int fnxrt_snap_read(fnxrt *rt, const char *file, fnxrt_snap **snap);               /* as above */
void fnxrt_snap_free(fnxrt_snap *snap);

#ifdef __cplusplus
}
#endif
#endif
