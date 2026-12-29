/* Structures shared by the files of src/. Only the tests use them from outside. */
#ifndef FNX_V4_INTERNAL_H
#define FNX_V4_INTERNAL_H
#include "../../runtime-host/src/json.h"
#include "../include/fnx_v4.h"
#include "../include/fnx_v4_map.h"

#define NOBODY UINT32_MAX
#define NEVER INT64_MAX

/* ---- instructions (isa.c) ---- */
struct isa_op { const char *name; uint64_t mask, value, used; uint8_t n; struct { uint8_t field, low, bits; } piece[8]; };
struct lane_op { uint32_t op, code; uint64_t used[2]; uint8_t n; struct { uint8_t field, low, bits; } piece[8]; };
struct instr { uint32_t op, present; uint16_t v[16]; };         /* present: bit f = the instruction has field f */
/* 0, or what is wrong with the word */
const char *v4_decode(uint64_t word, struct instr *i);
/* the same for a word of the lane: 72 bits, the low half first */
const char *v4_decode_lane(const uint64_t *word, struct instr *i);

/* ---- the program, checked (check.c) ---- */
enum { P_STATE = 1, P_OUTPUT = 2, P_CONSTANT = 4, P_WRITTEN = 8 };              /* what a register of a core is */
struct xsend { int64_t t; uint32_t slot; };
struct core {
  int exists, uses_memory;
  uint32_t rd;                  /* the registers below are double */
  uint16_t table[32];
  const uint64_t *words;
  uint32_t nwords;
  uint8_t *what;                /* R */
  uint16_t *init;               /* R */
  uint16_t *mail;               /* Cp: starting values of the mailbox, copy of cycle 0 */
  int64_t *read;                /* Cp: cycle of the first XRCV, NEVER if there is none */
  uint8_t *filled;              /* Cp: 1 if a batch fills it */
  struct xsend *x;              /* in order of cycle */
  uint32_t nx;
};
struct fast_lane {              /* of one FPGA (corsia-v4/CORSIA-v4.md): for whoever looks at registers and XSENDs it is one more core, number `cores`, */
  struct core core;             /* with V4_LANE_REGISTERS registers, no memory and no mailbox; `words` is empty */
  struct lane_slot { const uint64_t *words; uint32_t n; } slot[V4_LANE_SLOTS];       /* two numbers for each word, the low half first */
};
enum { T_STATE = 0, T_INPUT = 1, T_STOP = 2, T_OUTPUT = 3 };                    /* the numbers of the tables of the machine */
struct mail { uint32_t core, place; };
struct entry { uint32_t slot, name, word; struct mail *m; uint32_t nm; };       /* name: number in document order */
struct batch {
  uint32_t type, from, to;      /* FPGA, or V4_HOST */
  int64_t deadline, first;      /* first: cycle of the first XSEND */
  struct entry *e;
  uint32_t n, rows;
  uint32_t here, there;         /* number inside the FPGA that sends and inside the one that receives */
};
struct names { struct one_name { const char *s; uint32_t i, w, words; size_t off; } *x, **sorted; uint32_t n; size_t words32; };
struct program {
  uint32_t F, NX, NY, cores, R, Rn, Rnd, net, W, P, Cp;
  int64_t L, X, Q, vcpl;
  int fast;                     /* isa 5 or 105: the program is for a machine with the lane, and the three below hold */
  int64_t Lf, Sc, Pc;
  struct core *core;            /* [f * cores + c]: only through v4_core() */
  struct fast_lane *lane;       /* [f]; it exists if lane[f].core.exists */
  struct batch *b;
  uint32_t nb;
  int has_stop;
  struct names reg, in, out;
  uint8_t *arrives;             /* for each output */
  struct unused { uint32_t name, word; } *unused;       /* words of inputs that no core uses */
  uint32_t nunused;
};

/* ---- the tables of one FPGA (image.c) ---- */
struct arrival { uint32_t batch, base, first, steps; };
struct departure { uint32_t batch, base; };
struct tables {
  struct arrival in[V4_MAX_BATCHES];
  struct departure out[V4_MAX_BATCHES];
  uint32_t nin, nout, nagenda, ncollect, ndeliver, nstate;
  uint64_t *agenda, *collect, *deliver;                 /* 1, 4 and 4 words for each entry */
};
struct sizes { uint32_t L, NX, NY, W, CP, CN, NLOT, NAG, XF, ROWS, NCOLLECT, NDELIVER, P, DT, DP, LF, SC, LPC; };       /* of the machine, read from it. LF 0: no lane */

struct pool { struct block { struct block *next; max_align_t x[]; } *first; };

/* a run in progress (run.c) */
#define AHEAD 16u               /* an output this many cycles ahead of the last one delivered keeps its credit */
#define GROUPS 64u              /* a group of inputs is asked for only if its cycle is this near to the last one delivered */
#define SLOTS 32u               /* more than AHEAD + the largest Q */
struct cycle {                  /* a cycle of which something has arrived */
  uint32_t missing, word;       /* batches that are missing; word of the conditions */
  uint8_t *has;                 /* for each batch to the host: 1 arrived, 2 arrived and its credit is still here */
  uint32_t *val;                /* the outputs */
};
struct mail_of { uint32_t reg, word, fpga, core, place; };                      /* a mailbox that holds a word of a register */

struct fnx_v4 {
  fnx_port port;
  fnx_v4_options o;
  char *err;                    /* where the function in progress writes its text */

  const uint64_t *lane;         /* the words of the lane, from lane() to the end of program() */
  size_t nlane;

  /* the program that is open: all set back to 0 by program() */
  struct pool pool;             /* what lives as long as it */
  struct sizes size;
  struct program p;
  struct tables *t;             /* for each of its FPGAs */
  char *warnings;
  size_t nwarnings, cwarnings;
  struct mail_of *mail;         /* in order of register and word */
  size_t nmail;
  uint32_t *to_host, nto_host;  /* batches to the host, */
  uint32_t *order;              /* and for each batch its place in that list */
  uint32_t *from_host, nfrom_host;      /* batches from the host, in any order */
  uint32_t *flying;             /* for each batch from the host: copies whose credit has not come back */
  struct cycle slot[SLOTS];     /* cycle c of the run is in slot[c % SLOTS] */
  uint32_t *group;              /* the inputs of one cycle */

  /* the machine */
  uint64_t j;                   /* cycles done */
  uint16_t run;                 /* number of the last run: it always goes on */
  int clean;                    /* 1: no error, and all that travels is in the counts. 0: before the next load everything must be reset */
  fnx_batch b;
};

int v4_fail(fnx_v4 *v, int code, const char *f, ...) __attribute__((format(printf, 3, 4)));
/* n elements set to 0, freed together with the pool; NULL with the error written */
void *v4_new(fnx_v4 *v, struct pool *p, size_t n, size_t size);
void v4_free_pool(struct pool *p);
int v4_warn(fnx_v4 *v, const char *f, ...) __attribute__((format(printf, 2, 3)));

int v4_check(fnx_v4 *v, const struct fnx_json *doc, const uint64_t *instructions, size_t n);
int v4_double(const struct program *p, const struct core *c, uint32_t r);
static inline struct core *v4_core(const struct program *p, uint32_t f, uint32_t c) { return c == p->cores ? &p->lane[f].core : &p->core[f * p->cores + c]; }
static inline uint32_t v4_registers(const struct program *p, uint32_t c) { return c == p->cores ? V4_LANE_REGISTERS : p->R; }
/* flight.c: the rules about two instructions of FPGA f at once, with isa 5 */
int v4_in_flight(fnx_v4 *v, uint32_t f);
int v4_read_sizes(fnx_v4 *v, uint32_t f, struct sizes *s);
int v4_tables(fnx_v4 *v);
int v4_write_image(fnx_v4 *v, uint32_t f, uint16_t run);

/* places.c */
int v4_places(fnx_v4 *v);
uint32_t v4_place(void *x, uint32_t fpga, uint32_t core, uint32_t r, uint64_t k);
size_t v4_outside(void *x, uint32_t reg, uint32_t q, uint64_t k, fnx_place *out, size_t max);
int v4_arrives(void *x, uint32_t output);
/* run.c */
int v4_run(void *x, const fnx_run *c, uint32_t *done, char *err);
int v4_drain(fnx_v4 *v);        /* waits until no batch and no credit is on its way */
void v4_empty(fnx_v4 *v, struct cycle *s);
int v4_errors(fnx_v4 *v);       /* 0 if neither the machines nor the transport have an error to tell */

#define TRY(x) do { int e_ = (x); if (e_) return e_; } while (0)
#endif
