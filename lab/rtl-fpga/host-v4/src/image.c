/* From a checked program to the tables of the machine, and to the words that load it: the same choices as core-v4/modello/carica4.py,
 * step by step, so that the two images are equal bit for bit (docs/rtl-fpga/core-v4/PROGETTO-core-v4.md §2).
 *
 *   agenda    in order of cycle: "batch i is needed here" (its deadline) and "batch i begins here" (its first XSEND: a credit)
 *   collect   steps that take at most CN values from the queues of XSENDs to one row of a batch that leaves
 *   deliver   for each batch that arrives, steps that take at most CN words of a row to the mailboxes, one for each core
 *
 * A program that is right but does not fit in this machine is FNXRT_EUNSUITABLE. */
#include <stdlib.h>
#include <string.h>
#include "internal.h"

#define FITS(cond, ...) do { if (!(cond)) return v4_fail(v, FNXRT_EUNSUITABLE, __VA_ARGS__); } while (0)
#define NEW(x, n) do { if (!((x) = v4_new(v, w, (n), sizeof *(x)))) return FNXRT_EMEMORY; } while (0)
#define CORE V4_CORE
#define MACHINE V4_MACHINE

/* ---- sizes ---- */
int v4_read_sizes(fnx_v4 *v, uint32_t f, struct sizes *s) {
  uint64_t x[3], lane;
  for (uint32_t i = 0; i < 3; i++) TRY(v->port.read(v->port.x, f, MACHINE(V4_Z_REG, V4_R_SIZES + i), &x[i], 1, v->err));
  TRY(v->port.read(v->port.x, f, MACHINE(V4_Z_REG, V4_R_LANE), &lane, 1, v->err));
#define BITS(i, low, n) ((uint32_t)(x[i] >> (low) & ((1u << (n)) - 1)))
  *s = (struct sizes){.L = BITS(0, 0, 8), .NX = BITS(0, 8, 8), .NY = BITS(0, 16, 8), .W = BITS(0, 24, 16), .CP = BITS(0, 40, 16),
                      .CN = BITS(1, 0, 8), .NLOT = BITS(1, 8, 8), .NAG = BITS(1, 16, 16), .XF = BITS(1, 32, 16), .ROWS = BITS(1, 48, 16),
                      .NCOLLECT = BITS(2, 0, 16), .NDELIVER = BITS(2, 16, 16), .P = BITS(2, 32, 16), .DT = BITS(2, 48, 8), .DP = BITS(2, 56, 8),
                      .LF = lane & 0xff, .SC = lane >> 8 & 0xff, .LPC = lane >> 16 & 0xffff};
  return 0;
}

/* the values would be wrong, without any error, on a machine with other sizes: so they are read from every FPGA */
static int suitable(fnx_v4 *v) {
  const struct program *p = &v->p;
  const struct sizes *s = &v->size;
  FITS(p->F <= v->port.fpgas, "the program wants %u FPGAs, %u are open", p->F, v->port.fpgas);
  TRY(v4_read_sizes(v, 0, &v->size));
  for (uint32_t f = 1; f < p->F; f++) {
    struct sizes z;
    TRY(v4_read_sizes(v, f, &z));
    FITS(!memcmp(&z, s, sizeof z), "FPGA %u and FPGA 0 have cores with different sizes", f);
  }
  FITS(p->R == V4_REGISTERS && p->Rn == V4_NET, "R %u and Rn %u: a core has %u and %u", p->R, p->Rn, V4_REGISTERS, V4_NET);
  FITS(p->L == s->L && p->NX == s->NX && p->NY == s->NY, "the program is for L %lld and %u x %u cores, the machine has L %u and %u x %u", (long long)p->L,
       p->NX, p->NY, s->L, s->NX, s->NY);
  if (p->fast) {
    int used = 0;
    FITS(s->LF, "isa 5 or 105: the machine has no lane");
    FITS(p->Lf == s->LF && p->Sc == s->SC, "the program is for a lane with Lf %lld and Sc %lld, the machine has %u and %u", (long long)p->Lf, (long long)p->Sc, s->LF, s->SC);
    for (uint32_t f = 0; f < p->F; f++) used |= p->lane[f].core.exists;
    FITS(!used || p->Pc == s->LPC, "the program is for a lane with %lld words for each slot, the machine has %u", (long long)p->Pc, s->LPC);
  }
  FITS(!s->LF || p->cores < V4_REGISTERS, "%u cores: with a lane, which is one more, they are at most %u", p->cores, V4_REGISTERS - 1);
  FITS(p->L >= 3, "L = %lld: the core wants L >= 3", (long long)p->L);
  FITS(p->W <= s->W, "the program uses %u words of memory for each core, the machine has %u", p->W, s->W);
  FITS(p->vcpl <= V4_MAX_VCPL, "VCPL %lld is over %u", (long long)p->vcpl, V4_MAX_VCPL);
  FITS(p->Q <= V4_MAX_Q, "Q %lld is over %u", (long long)p->Q, V4_MAX_Q);
  FITS(s->NLOT <= V4_MAX_BATCHES && s->CN >= 1 && s->CN <= V4_MAX_LANES && s->XF >= 2 && !(s->XF & (s->XF - 1)) && s->DT >= 1,
       "this library does not know a machine with NLOT %u, CN %u, XF %u, DT %u", s->NLOT, s->CN, s->XF, s->DT);
  for (uint32_t i = 0; i < p->nb; i++)
    for (uint32_t e = 0; e < p->b[i].n; e++)
      for (uint32_t m = 0; m < p->b[i].e[e].nm; m++) FITS(p->b[i].e[e].m[m].place < s->CP, "a mailbox with more than %u places", s->CP);
  for (uint32_t n = 0; n < p->F * p->cores; n++) {
    const struct core *c = &p->core[n];
    uint64_t memory = 1;
    FITS(c->nwords <= s->P, "core [%u, %u]: %u instructions, a core has room for %u", n / p->cores, n % p->cores, c->nwords, s->P);
    if (c->uses_memory) TRY(v->port.read(v->port.x, n / p->cores, CORE(n % p->cores, V4_SP_CTL, V4_CTL_MEMORY), &memory, 1, v->err));
    FITS(memory, "core [%u, %u] has no memory, and the program uses it", n / p->cores, n % p->cores);
  }
  return 0;
}

/* ---- words of the tables ---- */
/* bits low, low + 1, ... of a number of 256 bits */
static void put(uint64_t *w, uint32_t low, uint64_t x) {
  w[low / 64] |= x << low % 64;
  if (low % 64 && x >> (64 - low % 64)) w[low / 64 + 1] |= x >> (64 - low % 64);
}

/* ---- the collection ---- */
struct use { uint32_t batch, word; int gone; };                 /* a slot goes to this word of this batch */
struct line {                                                   /* the queue of the XSENDs of a core, seen from its table */
  uint32_t core;
  const struct xsend *x, *end;                                  /* the first one that still has something to give */
  struct use *u;                                                /* its uses */
  uint32_t n, left;                                             /* how many, and how many are not gone */
};
struct lane { uint32_t core, word; int pops; };
struct step { int64_t when; uint32_t n; struct lane lane[V4_MAX_LANES]; };
struct slots { uint32_t *from; struct use *u; };                /* uses of slot s: u[from[s]] .. u[from[s + 1] - 1] */

static void next_xsend(struct line *l, const struct slots *s) {
  if (l->x == l->end) return;
  l->u = s->u + s->from[l->x->slot];
  l->n = l->left = s->from[l->x->slot + 1] - s->from[l->x->slot];
}
/* the first use that is not gone; if `like` is given, the one in the same row of the same batch. NULL if there is none */
static struct use *next_use(const struct line *l, const struct use *like) {
  for (uint32_t k = 0; k < l->n; k++)
    if (!l->u[k].gone && (!like || (l->u[k].batch == like->batch && l->u[k].word / V4_ROW == like->word / V4_ROW))) return &l->u[k];
  return NULL;
}

static int by_cycle_and_core(const void *a, const void *b) {
  const struct line *const *x = a, *const *y = b;
  int64_t t = (*x)->x->t, u = (*y)->x->t;
  return t != u ? (t < u ? -1 : 1) : (*x)->core < (*y)->core ? -1 : 1;
}

struct sent { int64_t t; uint32_t core; };
/* the most values in a queue with the engine that never pauses (with pauses they are fewer), one period after the other until the delay
 * of the collection repeats. A place is free some cycles after its step; an XSEND enters after a place freed in the same cycle */
static uint32_t fullest(const fnx_v4 *v, const struct step *s, uint32_t n, const struct sent *x, size_t nx, int64_t *in) {
  const int64_t V = v->p.vcpl, free_after = V4_QUEUE_MARGIN + v->size.DT;
  int64_t at = -1, before = 0, delay, periods = 0, most = 0;
  size_t i = 0;
  while (n && periods < 10000) {
    for (uint32_t q = 0; q < n; q++) at = at + 1 > s[q].when + periods * V ? at + 1 : s[q].when + periods * V;
    delay = at - periods * V;
    if (periods++ && (delay == before || delay < V + s[0].when)) break;
    before = delay;
  }
  at = -1;
  for (int64_t k = 0; k < periods; k++)
    for (uint32_t q = 0; q < n; q++) {
      at = at + 1 > s[q].when + k * V ? at + 1 : s[q].when + k * V;
      for (; i < nx * (size_t)periods && x[i % nx].t + (int64_t)(i / nx) * V < at + free_after; i++)
        if (++in[x[i % nx].core] > most) most = in[x[i % nx].core];
      for (uint32_t c = 0; c < s[q].n; c++) in[s[q].lane[c].core] -= s[q].lane[c].pops;
    }
  for (; i < nx * (size_t)periods; i++) if (++in[x[i % nx].core] > most) most = in[x[i % nx].core];
  return (uint32_t)most;
}

static int by_cycle(const void *a, const void *b) {
  const struct sent *x = a, *y = b;
  return x->t != y->t ? (x->t < y->t ? -1 : 1) : x->core < y->core ? -1 : 1;
}

static int collect(fnx_v4 *v, struct pool *w, uint32_t f) {
  const struct program *p = &v->p;
  const struct sizes *z = &v->size;
  struct tables *t = &v->t[f];
  struct slots s;
  struct line *l, **ready;
  struct step *st;
  struct sent *sent;
  uint32_t left[V4_MAX_BATCHES], nl = 0, n = 0, most, *at;
  int64_t now = -1, *in;
  size_t nx = 0, nu = 0;

  for (uint32_t c = 0; c <= p->cores; c++) nx += v4_core(p, f, c)->nx;
  for (uint32_t i = 0; i < t->nout; i++) nu += left[i] = p->b[t->out[i].batch].n;
  NEW(s.from, 0x10001);
  NEW(at, 0x10000);
  NEW(s.u, nu);
  NEW(l, p->cores + 1);
  NEW(ready, p->cores + 1);
  NEW(st, z->NCOLLECT);
  NEW(sent, nx);
  NEW(in, p->cores + 1);
  for (uint32_t i = 0; i < t->nout; i++)
    for (uint32_t e = 0; e < left[i]; e++) s.from[p->b[t->out[i].batch].e[e].slot + 1]++;
  for (uint32_t k = 0; k < 0x10000; k++) {
    s.from[k + 1] += s.from[k];
    at[k] = s.from[k];
  }
  for (uint32_t i = 0; i < t->nout; i++)                        /* in order of batch */
    for (uint32_t e = 0; e < left[i]; e++) s.u[at[p->b[t->out[i].batch].e[e].slot]++] = (struct use){i, e, 0};
  nx = 0;
  for (uint32_t c = 0; c <= p->cores; c++) {
    const struct core *q = v4_core(p, f, c);
    const int64_t early = c == p->cores ? p->L - p->Lf : 0;     /* a value of the lane is in its queue at s + Lf, not at s + L (CORSIA-v4 §10) */
    if (!q->nx) continue;
    l[nl] = (struct line){.core = c, .x = q->x, .end = q->x + q->nx};
    next_xsend(&l[nl++], &s);
    for (uint32_t k = 0; k < q->nx; k++) sent[nx++] = (struct sent){q->x[k].t - early, c};
  }
  if (nx) qsort(sent, nx, sizeof *sent, by_cycle);

  for (;;) {
    struct line *head = NULL;
    struct use like;
    struct step *q;
    uint32_t nr = 0;
    uint64_t *word;
    for (uint32_t k = 0; k < nl; k++) if (l[k].x != l[k].end) ready[nr++] = &l[k];
    if (!nr) break;
    FITS(n < z->NCOLLECT, "FPGA %u: more than %u steps to collect the batches", f, z->NCOLLECT);
    qsort(ready, nr, sizeof *ready, by_cycle_and_core);
    head = ready[0];
    now = now + 1 > head->x->t ? now + 1 : head->x->t;
    like = *next_use(head, NULL);
    q = &st[n];
    for (uint32_t k = 0; k < nr && q->n < z->CN && ready[k]->x->t <= now; k++) {
      struct line *x = ready[k];
      struct use *u = next_use(x, &like);
      if (!u) continue;
      u->gone = 1;
      if (x->x->t > q->when) q->when = x->x->t;
      q->lane[q->n++] = (struct lane){x->core, u->word % V4_ROW, !--x->left};
      if (x->left) continue;
      x->x++;
      next_xsend(x, &s);
    }
    left[like.batch] -= q->n;
    if (n && st[n - 1].when > q->when) q->when = st[n - 1].when;         /* the table is read in order */
    word = &t->collect[4 * n++];
    put(word, 0, (uint64_t)q->when);
    put(word, 16, like.batch);
    put(word, 22, like.word / V4_ROW);
    put(word, 32, !left[like.batch]);
    for (uint32_t k = 0; k < q->n; k++) put(word, 33 + 18 * k, 1 | q->lane[k].core << 1 | (uint32_t)q->lane[k].pops << 12 | q->lane[k].word << 13);
  }
  t->ncollect = n;
  FITS(n <= p->vcpl, "FPGA %u: %u steps to collect the batches in a period of %lld cycles: the delay would grow for ever", f, n, (long long)p->vcpl);
  most = fullest(v, st, n, sent, nx, in);
  FITS(most <= z->XF, "FPGA %u: %u values in a queue of XSENDs, there is room for %u", f, most, z->XF);
  return 0;
}

/* ---- the delivery ---- */
struct word { uint32_t core, place, word, order; };
struct group { uint32_t core, from, n; };
static int by_core(const void *a, const void *b) {
  const struct word *x = a, *y = b;
  return x->core != y->core ? (x->core < y->core ? -1 : 1) : x->order < y->order ? -1 : 1;
}
static int longest_first(const void *a, const void *b) {
  const struct group *x = a, *y = b;
  return x->n != y->n ? (x->n > y->n ? -1 : 1) : x->core < y->core ? -1 : 1;
}

static int deliver(fnx_v4 *v, struct pool *w, uint32_t f) {
  const struct sizes *z = &v->size;
  struct tables *t = &v->t[f];
  struct group *g;
  NEW(g, v->p.cores);
  for (uint32_t i = 0; i < t->nin; i++) {
    const struct batch *b = &v->p.b[t->in[i].batch];
    t->in[i].first = t->ndeliver;
    for (uint32_t row = 0; b->type != T_STOP && row < b->rows; row++) {
      const struct entry *e = b->e + row * V4_ROW, *end = b->e + (row + 1 < b->rows ? (row + 1) * V4_ROW : b->n);
      uint32_t n = 0, ng = 0;
      struct word *x;
      for (const struct entry *q = e; q < end; q++) n += q->nm;
      if (!n) continue;
      NEW(x, n);
      n = 0;
      for (const struct entry *q = e; q < end; q++)
        for (uint32_t m = 0; m < q->nm; m++, n++) x[n] = (struct word){q->m[m].core, q->m[m].place, (uint32_t)(q - e), n};
      qsort(x, n, sizeof *x, by_core);
      for (uint32_t k = 0; k < n; k++) {
        if (!k || x[k].core != x[k - 1].core) g[ng++] = (struct group){x[k].core, k, 0};
        g[ng - 1].n++;
      }
      while (ng) {                                              /* the cores with more words first: the steps are as few as possible */
        uint64_t *word = &t->deliver[4 * t->ndeliver];
        uint32_t still = 0;
        FITS(t->ndeliver < z->NDELIVER, "FPGA %u: more than %u steps to deliver the batches", f, z->NDELIVER);
        t->ndeliver++;
        qsort(g, ng, sizeof *g, longest_first);
        put(word, 0, row);
        for (uint32_t k = 0; k < ng && k < z->CN; k++) {
          const struct word *y = &x[g[k].from + --g[k].n];
          put(word, 10 + 28 * k, 1 | y->core << 1 | y->place << 12 | (uint64_t)y->word << 23);
        }
        for (uint32_t k = 0; k < ng; k++) if (g[k].n) g[still++] = g[k];
        ng = still;
      }
    }
    t->in[i].steps = t->ndeliver - t->in[i].first;
  }
  return 0;
}

/* ---- the agenda ---- */
struct appointment { int64_t t; uint32_t kind, i, input; };     /* kind: 0 a batch is needed, 1 a batch begins */
static int by_time(const void *a, const void *b) {
  const struct appointment *x = a, *y = b;
  return x->t != y->t ? (x->t < y->t ? -1 : 1) : x->kind != y->kind ? (x->kind < y->kind ? -1 : 1) : x->i < y->i ? -1 : 1;
}
static int agenda(fnx_v4 *v, struct pool *w, uint32_t f) {
  struct tables *t = &v->t[f];
  struct appointment *a;
  uint32_t n = 0;
  NEW(a, t->nin + t->nout);
  for (uint32_t i = 0; i < t->nin; i++) {
    const struct batch *b = &v->p.b[t->in[i].batch];
    if (b->type != T_STOP) a[n++] = (struct appointment){b->deadline, 0, i, b->type == T_INPUT};
  }
  for (uint32_t i = 0; i < t->nout; i++) a[n++] = (struct appointment){v->p.b[t->out[i].batch].first, 1, i, 0};
  FITS(n <= v->size.NAG, "FPGA %u: %u entries of agenda, there is room for %u", f, n, v->size.NAG);
  if (n) qsort(a, n, sizeof *a, by_time);
  for (uint32_t i = 0; i < n; i++) t->agenda[i] = (uint64_t)a[i].t | a[i].i << 16 | a[i].kind << 22 | a[i].input << 23;
  t->nagenda = n;
  return 0;
}

/* ---- all the tables ---- */
/* the rows of the batches one after the other, Q copies of each */
static int rows(fnx_v4 *v, uint32_t f, const struct batch *b, const char *way, uint32_t *base, uint32_t *next) {
  FITS(b->rows <= V4_MAX_ROWS, "FPGA %u: a batch of %u words, the most is %u", f, b->n, V4_MAX_ROWS * V4_ROW);
  *base = *next;
  *next += b->rows * (uint32_t)v->p.Q;
  FITS(*next <= v->size.ROWS, "FPGA %u: more than %u rows for the batches that %s", f, v->size.ROWS, way);
  return 0;
}

/* work that each period must fit in the period: if not the values are still right, but the FPGA pauses all the time (or, with `most`, it may) */
static int warn_about_work(fnx_v4 *v, uint32_t f) {
  const struct tables *t = &v->t[f];
  const int64_t V = v->p.vcpl;
  int64_t least = 0, most = 0;
  for (uint32_t i = 0; i < t->nin; i++) {
    uint32_t steps = t->in[i].steps ? t->in[i].steps : 1;
    if (v->p.b[t->in[i].batch].type != T_INPUT) least += V4_BATCH_CYCLES + steps;                /* held inputs do not arrive */
    most += 2 * V4_BATCH_CYCLES + steps;                                                         /* looked at twice, if too early */
  }
  if (t->nagenda > V) TRY(v4_warn(v, "FPGA %u: %u entries of agenda in a period of %lld: it pauses all the time", f, t->nagenda, (long long)V));
  if (least > V) TRY(v4_warn(v, "FPGA %u: %lld cycles of delivery in a period of %lld: it pauses all the time", f, (long long)least, (long long)V));
  else if (most > V)
    TRY(v4_warn(v, "FPGA %u: up to %lld cycles of delivery in a period of %lld, with streamed inputs or batches ahead of time: it may pause", f, (long long)most,
                (long long)V));
  return 0;
}

int v4_tables(fnx_v4 *v) {
  struct program *p = &v->p;
  const struct sizes *z = &v->size;
  TRY(suitable(v));
  if (!(v->t = v4_new(v, &v->pool, p->F, sizeof *v->t))) return FNXRT_EMEMORY;
  for (uint32_t i = 0; i < p->nunused; i++) TRY(v4_warn(v, "input %s, word %u: no core uses it", p->in.x[p->unused[i].name].s, p->unused[i].word));
  for (uint32_t i = 0; i < p->nb; i++) {
    struct batch *b = &p->b[i];
    struct tables *t;
    if (b->to != V4_HOST) {
      t = &v->t[b->to];
      FITS(t->nin < z->NLOT, "FPGA %u: more than %u batches arrive", b->to, z->NLOT);
      t->in[t->nin].batch = i;
      b->there = t->nin++;
      t->nstate += b->type == T_STATE;
    }
    if (b->from != V4_HOST) {
      t = &v->t[b->from];
      FITS(t->nout < z->NLOT, "FPGA %u: more than %u batches leave", b->from, z->NLOT);
      t->out[t->nout].batch = i;
      b->here = t->nout++;
    }
    if (b->to == V4_HOST) b->there = i;                         /* the host knows a batch by its number in the program */
    if (b->from == V4_HOST) b->here = i;
  }
  for (uint32_t f = 0; f < p->F; f++) {
    struct tables *t = &v->t[f];
    struct pool w = {NULL};
    uint32_t in = 0, out = 0;
    int e;
    for (uint32_t i = 0; i < t->nin; i++) TRY(rows(v, f, &p->b[t->in[i].batch], "arrive", &t->in[i].base, &in));
    for (uint32_t i = 0; i < t->nout; i++) TRY(rows(v, f, &p->b[t->out[i].batch], "leave", &t->out[i].base, &out));
    if (!(t->agenda = v4_new(v, &v->pool, z->NAG, 8)) || !(t->collect = v4_new(v, &v->pool, z->NCOLLECT, 32)) ||
        !(t->deliver = v4_new(v, &v->pool, z->NDELIVER, 32))) return FNXRT_EMEMORY;
    if (!(e = collect(v, &w, f)) && !(e = deliver(v, &w, f))) e = agenda(v, &w, f);
    v4_free_pool(&w);
    if (e || (e = warn_about_work(v, f))) return e;
  }
  return 0;
}

/* ---- the words that load an FPGA (ISA §5.6), with the engine stopped: everything, also the cores without a program, the registers and
 * the memory at 0. The unused word of a step of the collection is written too: the machine ignores it ---- */
static int write_core(fnx_v4 *v, uint32_t f, uint32_t c, uint64_t *w) {
  const struct program *p = &v->p;
  const struct core *q = v4_core(p, f, c);
#define WRITE(a, d, n) TRY(v->port.write(v->port.x, f, a, d, n, v->err))
  if (q->nwords) WRITE(CORE(c, V4_SP_PROG, 0), q->words, q->nwords);
  for (uint32_t i = 0; i < 32; i++) w[i] = q->table[i];
  w[V4_CTL_LENGTH] = q->nwords;
  w[V4_CTL_RD] = q->rd;
  WRITE(CORE(c, V4_SP_CTL, 0), w, V4_CTL_RD + 1);
  for (uint32_t r = 0; r < V4_REGISTERS; r++) w[r] = q->exists ? q->init[r] : 0;
  WRITE(CORE(c, V4_SP_REG, 0), w, V4_REGISTERS);
  for (uint32_t i = 0; i < v->size.CP; i++) {
    w[2 * i] = q->exists && i < p->Cp ? q->mail[i] : 0;
    w[2 * i + 1] = 0;
  }
  WRITE(CORE(c, V4_SP_CTL, V4_CTL_MAILBOX), w, 2 * v->size.CP);
  memset(w, 0, 8 * (size_t)p->W);
  WRITE(CORE(c, V4_SP_MEM, 0), w, p->W);
  return 0;
}

/* the lane, also of an FPGA or of a program that has none: with the lengths of the program before it would go on */
static int write_lane(fnx_v4 *v, uint32_t f, uint64_t *w) {
  const struct program *p = &v->p;
  const struct fast_lane *q = &p->lane[f];
  for (uint32_t s = 0; s < V4_LANE_SLOTS; s++)                  /* the two halves of a word are one after the other here and there */
    if (q->slot[s].n) WRITE(CORE(p->cores, V4_SP_PROG, V4_LANE_WORD(s, 0, 0)), q->slot[s].words, 2 * q->slot[s].n);
  for (uint32_t i = 0; i < 32; i++) w[i] = q->core.table[i];
  for (uint32_t s = 0; s < V4_LANE_SLOTS; s++) w[V4_CTL_LANE_LENGTHS + s] = q->slot[s].n;
  WRITE(CORE(p->cores, V4_SP_CTL, 0), w, V4_CTL_LANE_LENGTHS + V4_LANE_SLOTS);
  for (uint32_t r = 0; r < V4_LANE_REGISTERS; r++) w[r] = q->core.exists ? q->core.init[r] : 0;
  WRITE(CORE(p->cores, V4_SP_REG, 0), w, V4_LANE_REGISTERS);
  return 0;
}

int v4_write_image(fnx_v4 *v, uint32_t f, uint16_t run) {
  const struct program *p = &v->p;
  const struct tables *t = &v->t[f];
  struct pool pool = {NULL};
  size_t most = 2 * (size_t)v->size.CP;
  uint64_t *w;
  int e = 0;
  if (most < V4_LANE_REGISTERS) most = V4_LANE_REGISTERS;
  if (most < p->W) most = p->W;
  if (!(w = v4_new(v, &pool, most, 8))) return FNXRT_EMEMORY;
  for (uint32_t c = 0; c < p->cores && !e; c++) e = write_core(v, f, c, w);
  if (!e && v->size.LF) e = write_lane(v, f, w);
  v4_free_pool(&pool);
  if (e) return e;
  if (t->nagenda) WRITE(MACHINE(V4_Z_AGENDA, 0), t->agenda, t->nagenda);
  if (t->ncollect) WRITE(MACHINE(V4_Z_COLLECT, 0), t->collect, 4 * t->ncollect);
  if (t->ndeliver) WRITE(MACHINE(V4_Z_DELIVER, 0), t->deliver, 4 * t->ndeliver);
  {
    uint64_t in[2 * V4_MAX_BATCHES], out[2 * V4_MAX_BATCHES];
    const uint64_t reg[][2] = {{V4_R_VCPL, (uint64_t)p->vcpl}, {V4_R_J, 0}, {V4_R_RUN, run}, {V4_R_HAS_STOP, (uint64_t)p->has_stop},
                               {V4_R_NAGENDA, t->nagenda}, {V4_R_NCOLLECT, t->ncollect}, {V4_R_NSTATE, t->nstate}, {V4_R_RND, p->Rnd}, {V4_R_Q, (uint64_t)p->Q}};
    for (uint32_t i = 0; i < t->nin; i++) {
      const struct arrival *x = &t->in[i];
      const struct batch *b = &p->b[x->batch];
      in[2 * i] = b->type | (uint64_t)x->base << 2 | (uint64_t)b->rows << 18 | (uint64_t)x->first << 28 | (uint64_t)x->steps << 44;
      in[2 * i + 1] = b->from | (uint64_t)b->here << 8;
    }
    for (uint32_t i = 0; i < t->nout; i++) {
      const struct batch *b = &p->b[t->out[i].batch];
      out[2 * i] = t->out[i].base | (uint64_t)b->rows << 16;
      out[2 * i + 1] = b->to | (uint64_t)b->there << 8;
    }
    if (t->nin) WRITE(MACHINE(V4_Z_ARRIVALS, 0), in, 2 * t->nin);
    if (t->nout) WRITE(MACHINE(V4_Z_DEPARTURES, 0), out, 2 * t->nout);
    for (size_t i = 0; i < sizeof reg / sizeof *reg; i++) WRITE(MACHINE(V4_Z_REG, reg[i][0]), &reg[i][1], 1);
  }
  return 0;
}
