/* Structures of the core, shared by its files. Outside src/ nobody uses them, except the tests of the operations. */
#ifndef FNX_INTERNAL_H
#define FNX_INTERNAL_H
#include "../include/fnx_rt.h"
#include "json.h"

#define MAX_WORDS FNX_MAX_WORDS

enum condition { BROKEN, MUST_LOAD, GOOD, MUST_RESTORE };       /* BROKEN: opening failed */

/* The state by name sits in 32-bit words, one name after the other: registers, outputs, memories. `off` is the place of the first. */
struct chip_reg {
  const char *name;
  uint32_t w, np, copies;       /* np 16-bit words; `copies` also counts the master */
  size_t places;                /* in rt->places: copies * np, the master first */
  size_t off;
  size_t cache;                 /* place in the cones' cache, SIZE_MAX if no cone reads it and it is not derived */
  int derived;
};
struct part { const char *name; uint32_t reg, bit, w; };
struct piece { uint32_t f, a; };
struct memory {
  const char *name;
  uint32_t f, a, w, wpe, entries;
  struct piece *pieces;         /* NULL: the entries are one after the other from `a` of FPGA f. If not the memory is cut (ISA §6, `pezzi`), f and a are not used: */
  uint32_t bank;                /* banks of `bank` entries, and in each bank a piece for each of the wpe words of an entry, one word per entry */
  size_t off;
  int loadable;                 /* 1: whoever wrote the program vouches that `derivati` has every value worked out from its contents (ISA §8) */
  uint32_t *image;              /* first contents, words32(w) words per entry; NULL if the program has none for it */
  const char *path;             /* the file that they come from, NULL if none */
};
struct output { const char *name; uint32_t w, np; size_t places, off, bench; };
struct input { const char *name; uint32_t w; size_t bench; int given; };
struct name { const char *name; int scope, type; uint32_t i; };

/* a cone (`derivati` of ISA §8), ready to be computed */
struct arg { int is_const; size_t off; uint32_t w; };           /* in rt->constants or in rt->calc */
struct node { int op; uint32_t w, nargs, i0; size_t args, off; };
struct fetch { size_t cache, off; uint32_t bit, w; };           /* a register, or a part of it, from the cache to calc */
struct derived { uint32_t reg, mem, level; size_t fetch, nfetch, nodes, nnodes; struct arg addr; };

struct access { uint32_t f, a; size_t v; };                     /* v: half word (16 bits) of the value */
struct list { struct access *x; size_t n, cap; };               /* whoever uses it starts it from zero and calls free(x) */

struct queue {                  /* groups already given by the bench, from cycle rt->j on */
  uint32_t *v;
  size_t first, n, cap;         /* in groups */
  int error;                    /* 0, or the code of the error that sits at the end, at cycle j + n */
  char text[512];
};

struct fnxrt {
  enum condition cond;
  int inside;                   /* 1: we are inside a run, or a bench function */
  int code;                     /* of the last error, with its text */
  char text[1024];
  fnx_backend s;
  char *json, *warnings;
  uint64_t *instr;
  struct fnx_json doc;
  uint8_t fingerprint[32];

  struct chip_reg *reg; uint32_t nreg;
  struct part *parts; uint32_t nparts;
  struct memory *mem; uint32_t nmem;
  uint64_t *lane; size_t nlane;                                 /* isa 5 and 105: the words of the lane, two numbers each; otherwise NULL */
  int with_images;                                              /* 1: isa 104 or 105 */
  struct output *outs; uint32_t nouts;
  struct input *ins; uint32_t nins;
  const char *cnd[16]; int ncnd;
  fnx_place *places; size_t nplaces;
  struct name *names; uint32_t nnames;
  uint32_t *tab; size_t mtab;                                   /* from (scope, name) to the number + 1 */
  size_t nstate;                                                /* words of the whole state */
  size_t nwin, nwout;                                           /* words of the bench data */

  struct derived *der; size_t nder;
  uint32_t *order;                                              /* derived registers in order of level */
  struct node *nodes; struct arg *args; struct fetch *fetch;
  uint32_t *constants, *calc, *cache;
  size_t ncache, ncalc;
  uint32_t *used; size_t nused;                                 /* registers that the cones read and that are not derived */
  struct list lmem;                                             /* room already taken for the reads of one level */

  uint32_t *group;                                              /* MAX_WORDS words */
  uint32_t *touched;                                            /* one place per register, 0 outside a deposit */
  fnx_place *outside; size_t coutside;

  uint64_t j;
  uint32_t *held; int held_dirty;
  uint32_t *last;                                               /* the last group given to the backend */
  struct queue queue;
  uint32_t chunk;                                               /* 0: default */
};

struct fnxrt_snap {
  uint8_t fingerprint[32];
  uint64_t j;
  size_t nstate, nqueue, ngroup;                                /* words of state, groups, words per group */
  int error;                                                    /* 1: after the groups there is a bench error */
  uint32_t v[];                                                 /* state, then groups */
};

static inline uint32_t words32(uint32_t w) { return w / 32 + (w % 32 != 0); }
static inline uint32_t words16(uint32_t w) { return w / 16 + (w % 16 != 0); }
/* 1 if `v` has a bit set above w */
static inline int too_wide(const uint32_t *v, uint32_t w) { return w % 32 && v[w / 32] >> w % 32; }
/* w bits from `bit` of a into d, and the opposite */
void fnx_extract(uint32_t *d, const uint32_t *a, uint32_t bit, uint32_t w);
void fnx_insert(uint32_t *d, const uint32_t *a, uint32_t bit, uint32_t w);

/* sets the text and returns `code` */
int fnx_error(fnxrt *rt, int code, const char *f, ...) __attribute__((format(printf, 3, 4)));
int fnx_no_memory(fnxrt *rt);
struct piece fnx_word(const struct memory *m, uint32_t entry, uint32_t k);        /* state.c: where word k of an entry is */
/* 0 if the condition is good (or also must-restore, with `or_must_restore`) and we are not inside a run */
int fnx_ready(fnxrt *rt, int or_must_restore);
/* error returned by the backend: fixes the code, sets the text, and the condition becomes "must load" */
int fnx_backend_failed(fnxrt *rt, int code, const char *where, const char *text);

/* state.c. The `prepare` functions take memory and do not touch the machine */
int fnx_prepare(fnxrt *rt, struct list *l, const fnx_place *places, uint32_t np, size_t word, uint64_t k);     /* one copy */
int fnx_prepare_register(fnxrt *rt, struct list *l, uint32_t r, size_t word, uint64_t k);                      /* all of them, and outside */
int fnx_read_list(fnxrt *rt, struct list *l, uint32_t *v);      /* adds the bits: v starts from 0 */
int fnx_write_list(fnxrt *rt, struct list *l, const uint32_t *v);
int fnx_prepare_derived(fnxrt *rt, struct list *read, struct list *write, uint64_t k);  /* what fnx_recompute wants, in cycle k */
int fnx_write_images(fnxrt *rt);                                /* the first contents of the memories, zeros included */
int fnx_check_width(fnxrt *rt, const uint32_t *v, uint32_t w, const char *name); /* bits above the width read from the machine */
void fnx_empty_queue(struct queue *c);

/* derived.c */
int fnx_op_find(const char *name);
int fnx_op_args(int op);        /* how many arguments, -1 if any number */
enum { RULE_SAME, RULE_SHIFT, RULE_COMPARE, RULE_SIGNED, RULE_MUX, RULE_SLICE, RULE_CONCAT, RULE_REPL, RULE_CONST };
int fnx_op_rule(int op);
size_t fnx_op_scratch(uint32_t w);      /* words of `scratch` that are needed */
/* d = op(a...), except concat, which has any number of arguments. The arguments have no bits above the width and d is not one of them */
void fnx_op(int op, uint32_t w, const uint32_t *const *a, const uint32_t *wa, uint32_t i0, uint32_t *d, uint32_t *scratch);
int fnx_recompute(fnxrt *rt, struct list *read, struct list *write);
#endif
