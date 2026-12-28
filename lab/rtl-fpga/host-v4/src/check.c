/* The static checks of an ISA v4 program with V = 1 (docs/rtl-fpga/isa-v4/ISA-v4.md §2, §4, §5, §8): the same as `Programma` in
 * isa-v4/modello_v4.py and, with the lane, in corsia-v4/modello_v5.py (docs/rtl-fpga/corsia-v4/CORSIA-v4.md §9), except those the core of the host program has already done on the names (runtime-host/src/program.c).
 * In addition the master, the copies and the mailboxes of a register must start equal. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "internal.h"
#include "isa_table.h"

#define D (v->doc)
#define N(i) (D->x[i])
#define WRONG(...) return v4_fail(v->v, FNXRT_EPROGRAM, __VA_ARGS__)
#define MUST(cond, ...) do { if (!(cond)) WRONG(__VA_ARGS__); } while (0)
#define MOST ((int64_t)1 << 40)         /* a larger number in the document is refused: here nothing overflows */

struct set { uint64_t *x; size_t n, cap; };                     /* of keys that are not 0 */
struct check {
  fnx_v4 *v;
  const struct fnx_json *doc;
  struct program *p;
  int64_t *slot;                /* [f << 16 | slot]: 0 nobody writes it, or 1 + cycle of its XSEND */
  uint32_t *used;               /* 0 in no batch, or 1 + the last batch that has it */
  struct set net;               /* places of the network taken, modulo VCPL */
};

/* ---- reading ---- */
static int number(struct check *v, uint32_t i, const char *what, int64_t min, int64_t max, int64_t *x) {
  MUST(i && N(i).type == J_INTEGER, "%s: an integer is needed", what);
  MUST(N(i).v.i >= min && N(i).v.i <= max, "%s: %lld outside %lld-%lld", what, (long long)N(i).v.i, (long long)min, (long long)max);
  *x = N(i).v.i;
  return 0;
}
static int number32(struct check *v, uint32_t i, const char *what, int64_t min, int64_t max, uint32_t *x) {
  int64_t y = 0;
  TRY(number(v, i, what, min, max, &y));
  *x = (uint32_t)y;
  return 0;
}
static int list(struct check *v, uint32_t i, const char *what) {
  MUST(i && N(i).type == J_LIST, "%s: a list is needed", what);
  return 0;
}
/* [a, b] with 0 <= a < na, 0 <= b < nb */
static int pair(struct check *v, uint32_t i, const char *what, uint32_t na, uint32_t nb, uint32_t *a, uint32_t *b) {
  uint32_t k = fnx_json_child(D, i);
  MUST(N(i).type == J_LIST && N(i).n == 2, "%s: a pair is needed", what);
  TRY(number32(v, k, what, 0, (int64_t)na - 1, a));
  return number32(v, N(k).next, what, 0, (int64_t)nb - 1, b);
}
/* zones of registers with two copies, one for each parity of the cycle (§2.3) */
int v4_double(const struct program *p, const struct core *c, uint32_t r) { return r >= p->net ? r < p->net + p->Rnd : r < c->rd; }

/* ---- names ---- */
static int by_text(const void *a, const void *b) { return strcmp((*(struct one_name *const *)a)->s, (*(struct one_name *const *)b)->s); }
static int read_names(struct check *v, const char *key, struct names *t) {
  uint32_t o = fnx_json_find(D, 0, key), i = 0;
  MUST(o && N(o).type == J_OBJECT, "%s: an object is needed", key);
  t->n = N(o).n;
  if (!(t->x = v4_new(v->v, &v->v->pool, t->n, sizeof *t->x)) || !(t->sorted = v4_new(v->v, &v->v->pool, t->n, sizeof(void *)))) return FNXRT_EMEMORY;
  for (uint32_t k = fnx_json_child(D, o); k; k = N(k).next, i++) {
    struct one_name *x = t->sorted[i] = &t->x[i];
    x->s = D->t + N(k).key;
    x->i = i;
    TRY(number32(v, fnx_json_find(D, k, "w"), "width of a name", 1, MOST >> 16, &x->w));
    x->words = (x->w + 15) / 16;
    x->off = t->words32;
    t->words32 += (x->w + 31) / 32;
  }
  if (t->n) qsort(t->sorted, t->n, sizeof *t->sorted, by_text);
  return 0;
}
static struct one_name *find_name(const struct names *t, const char *s) {
  struct one_name x = {.s = s}, *y = &x, **r = t->n ? bsearch(&y, t->sorted, t->n, sizeof *t->sorted, by_text) : NULL;
  return r ? *r : NULL;
}

/* ---- parameters and cores ---- */
static int power_of_two(int64_t x) { return x >= 1 && !(x & (x - 1)); }
static int parameters(struct check *v) {
  struct program *p = v->p;
  int64_t P, isa, flights;
#define FIELD(name, min, max, x) TRY(number(v, fnx_json_find(D, 0, name), name, min, max, x))
#define FIELD32(name, min, max, x) TRY(number32(v, fnx_json_find(D, 0, name), name, min, max, x))
  FIELD("isa", 4, 105, &isa);
  MUST(isa == 4 || isa == 5 || isa == 104 || isa == 105, "isa %lld: 4 is needed, or 5, or one of them + 100", (long long)isa);
  p->fast = isa % 100 == 5;                     /* + 100: the memories have first contents, that the core of the host program writes after the load */
  FIELD("voli", 1, 1, &flights);
  FIELD32("F", 1, 8, &p->F);
  FIELD32("NX", 1, 2048, &p->NX);
  FIELD32("NY", 1, 2048, &p->NY);
  FIELD32("R", 1, 2048, &p->R);
  FIELD32("Rn", 1, p->R / 2, &p->Rn);
  FIELD32("Rnd", 0, p->Rn, &p->Rnd);
  FIELD32("W", 1, 32768, &p->W);
  FIELD("P", -MOST, MOST, &P);
  FIELD32("Cp", 0, 2048, &p->Cp);
  FIELD("L", 1, MOST, &p->L);
  FIELD("X", 1, MOST, &p->X);
  FIELD("Q", 1, MOST, &p->Q);
  FIELD("vcpl", p->L, MOST, &p->vcpl);
  p->P = (uint32_t)(P < 0 ? 0 : P > UINT32_MAX ? UINT32_MAX : P);
  p->cores = p->NX * p->NY;
  p->net = p->R - p->Rn;
  MUST(p->cores <= 2048, "NX x NY = %u: more than 2048 cores", p->cores);
  MUST(power_of_two(p->Rn), "Rn = %u is not a power of two", p->Rn);
  MUST(!(p->Rnd & 1) && (!p->Rnd || !(p->net & 1)), "Rnd = %u: the double zone of the network is made of pairs", p->Rnd);
  MUST(!P || P > 0, "P = %lld", (long long)P);
  if (!p->fast) return 0;
  /* CORSIA-v4 §9, K1 and K13 */
  MUST(v->v->lane, "the words of the lane are missing");
  MUST(p->cores < V4_REGISTERS, "NX x NY = %u: with the lane at most %u cores", p->cores, V4_REGISTERS - 1);
  FIELD("Lf", 2, p->L - 1, &p->Lf);
  FIELD("Sc", 1, 255, &p->Sc);
  FIELD("Pc", 0, 4096, &p->Pc);
  MUST(!p->Rnd, "Rnd = %u: with the lane there are no double zones", p->Rnd);
  for (uint32_t i = 0; i < D->n; i++) MUST(N(i).type != J_REAL && N(i).type != J_TRUE && N(i).type != J_FALSE, "with the lane every number of the document is an integer");
  return 0;
}

/* the table of LUT and the starting values, of a core or of a lane with n registers */
static int read_table(struct check *v, uint32_t k, struct core *x, uint32_t n, const char *what) {
  uint32_t a, b, z = 0, i = fnx_json_find(D, k, "tabella");
  if (!(x->what = v4_new(v->v, &v->v->pool, n, 1)) || !(x->init = v4_new(v->v, &v->v->pool, n, 2))) return FNXRT_EMEMORY;
  TRY(list(v, i, what));
  MUST(N(i).n == 32, "%s: the table of LUT has %u entries instead of 32", what, N(i).n);
  for (i = fnx_json_child(D, i); i; i = N(i).next) {
    TRY(number32(v, i, what, 0, 0xffff, &a));
    x->table[z++] = (uint16_t)a;
  }
  i = fnx_json_find(D, k, "init");
  TRY(list(v, i, what));
  for (i = fnx_json_child(D, i); i; i = N(i).next) {
    TRY(pair(v, i, what, n, 0x10000, &a, &b));
    MUST(!(x->what[a] & P_CONSTANT), "%s: register %u has two starting values", what, a);
    x->what[a] |= P_CONSTANT;                   /* until a name says it is state */
    x->init[a] = (uint16_t)b;
  }
  return 0;
}

/* the core of the host program has already looked at the list of the lanes and at where their programs are */
static int read_lane(struct check *v, uint32_t k) {
  struct program *p = v->p;
  uint32_t f, start, s = 0;
  struct fast_lane *x;
  char what[40];
  TRY(number32(v, fnx_json_find(D, k, "fpga"), "lane, fpga", 0, (int64_t)p->F - 1, &f));
  snprintf(what, sizeof what, "lane of FPGA %u", f);
  x = &p->lane[f];
  x->core.exists = 1;
  TRY(read_table(v, k, &x->core, V4_LANE_REGISTERS, what));
  for (uint32_t i = fnx_json_child(D, fnx_json_find(D, k, "posti")); i; i = N(i).next, s++) {
    MUST(s < V4_LANE_SLOTS, "%s: more than %u slots", what, V4_LANE_SLOTS);
    TRY(pair(v, i, what, UINT32_MAX, UINT32_MAX, &start, &x->slot[s].n));
    MUST((size_t)start + x->slot[s].n <= v->v->nlane, "%s: a program past the end of the file", what);
    MUST(x->slot[s].n <= p->Pc, "%s, slot %u: %u words, more than Pc", what, s, x->slot[s].n);
    x->slot[s].words = v->v->lane + 2 * (size_t)start;
  }
  return 0;
}

static int read_core(struct check *v, uint32_t k, const uint64_t *instructions, size_t n) {
  struct program *p = v->p;
  struct pool *pool = &v->v->pool;
  uint32_t f, c, a, b, start, i;
  struct core *x;
  char what[40];
  TRY(number32(v, fnx_json_find(D, k, "fpga"), "core, fpga", 0, (int64_t)p->F - 1, &f));
  TRY(number32(v, fnx_json_find(D, k, "core"), "core, core", 0, (int64_t)p->cores - 1, &c));
  snprintf(what, sizeof what, "core [%u, %u]", f, c);
  x = v4_core(p, f, c);
  MUST(!x->exists, "%s appears twice", what);
  x->exists = 1;
  TRY(number32(v, fnx_json_find(D, k, "Rd"), what, 0, p->net, &x->rd));
  MUST(!(x->rd & 1), "%s: Rd = %u is odd", what, x->rd);
  MUST(!p->fast || !x->rd, "%s: Rd = %u: with the lane there are no double zones", what, x->rd);
  TRY(number32(v, fnx_json_find(D, k, "inizio"), what, 0, (int64_t)n, &start));
  TRY(number32(v, fnx_json_find(D, k, "lunghezza"), what, 0, (int64_t)n - start, &x->nwords));
  x->words = instructions + start;
  if (!(x->mail = v4_new(v->v, pool, p->Cp, 2)) ||
      !(x->read = v4_new(v->v, pool, p->Cp, sizeof *x->read)) || !(x->filled = v4_new(v->v, pool, p->Cp, 1))) return FNXRT_EMEMORY;
  for (i = 0; i < p->Cp; i++) x->read[i] = NEVER;
  TRY(read_table(v, k, x, p->R, what));
  if (!(i = fnx_json_find(D, k, "cassetta"))) return 0;
  TRY(list(v, i, what));
  for (i = fnx_json_child(D, i); i; i = N(i).next) {
    TRY(pair(v, i, what, p->Cp, 0x10000, &a, &b));
    x->mail[a] = (uint16_t)b;                   /* if a place appears twice the last one holds, as in the Python model */
  }
  return 0;
}

/* ---- the map of the names: places (§2.4). Shape, width and overlaps have been checked by the core ---- */
static int one_place(struct check *v, uint32_t i, const char *name, uint32_t what, struct core **c, uint32_t *r) {
  uint32_t k = fnx_json_child(D, i), f, n;
  MUST(N(i).type == J_LIST && N(i).n == 3, "%.100s: a place is [FPGA, core, register]", name);
  TRY(number32(v, k, "a place", 0, (int64_t)v->p->F - 1, &f));
  TRY(number32(v, k = N(k).next, "a place", 0, (int64_t)v->p->cores - !v->p->fast, &n));
  TRY(number32(v, N(k).next, "a place", 0, (int64_t)v4_registers(v->p, n) - 1, r));
  *c = v4_core(v->p, f, n);
  MUST((*c)->exists, "%.100s: core [%u, %u] does not exist", name, f, n);
  MUST(!(*r & 1) || !v4_double(v->p, *c, *r), "%.100s: register %u of core [%u, %u] is the odd half of a double place", name, *r, f, n);
  (*c)->what[*r] |= (uint8_t)what;
  return 0;
}
static int places(struct check *v, uint32_t l, const struct one_name *x, uint32_t what) {
  struct core *c;
  uint32_t r;
  TRY(list(v, l, "places of a name"));
  MUST(N(l).n == x->words, "%.100s: %u places for %u words", x->s, N(l).n, x->words);
  for (uint32_t i = fnx_json_child(D, l); i; i = N(i).next) TRY(one_place(v, i, x->s, what, &c, &r));
  return 0;
}
static int map(struct check *v) {
  struct program *p = v->p;
  uint32_t i = 0;
  for (uint32_t k = fnx_json_child(D, fnx_json_find(D, 0, "registri")); k; k = N(k).next, i++) {
    uint32_t copies = fnx_json_find(D, k, "copie");
    TRY(places(v, fnx_json_find(D, k, "padrone"), &p->reg.x[i], P_STATE));
    TRY(list(v, copies, "copie"));
    for (copies = fnx_json_child(D, copies); copies; copies = N(copies).next) TRY(places(v, copies, &p->reg.x[i], P_STATE));
  }
  i = 0;
  for (uint32_t k = fnx_json_child(D, fnx_json_find(D, 0, "uscite")); k; k = N(k).next, i++)
    TRY(places(v, fnx_json_find(D, k, "parole"), &p->out.x[i], P_OUTPUT));
  for (uint32_t n = 0; n < p->F * (p->cores + 1); n++) {
    const uint32_t at = n % (p->cores + 1);
    struct core *c = v4_core(p, n / (p->cores + 1), at);
    for (uint32_t r = 0; c->exists && r < v4_registers(p, at); r++) {
      if (c->what[r] & P_STATE) c->what[r] &= (uint8_t)~P_CONSTANT;
      MUST(!(c->what[r] & P_CONSTANT) || !v4_double(p, c, r), "core [%u, %u]: constant %u in a double zone (§2.5)", n / (p->cores + 1), at, r);
    }
  }
  return 0;
}

/* ---- instructions ---- */
static int put(struct check *v, struct set *s, uint64_t k, int *fresh) {
  size_t h;
  if (2 * (s->n + 1) > s->cap) {
    struct set z = {NULL, 0, s->cap ? 2 * s->cap : 1024};
    if (!(z.x = calloc(z.cap, 8))) return v4_fail(v->v, FNXRT_EMEMORY, "host memory exhausted");
    for (size_t i = 0; i < s->cap; i++) if (s->x[i]) TRY(put(v, &z, s->x[i], fresh));
    free(s->x);
    *s = z;
  }
  for (h = (size_t)(k * 0x9e3779b97f4a7c15u >> 16) & (s->cap - 1); s->x[h]; h = (h + 1) & (s->cap - 1))
    if (s->x[h] == k) return *fresh = 0;
  s->x[h] = k;
  s->n++;
  *fresh = 1;
  return 0;
}

/* a message from core a to core b that enters the network at cycle t (§4: first along x, then along y): its links and its arrival
 * must be free, modulo VCPL. *h: how many cycles it takes */
static int route(struct check *v, uint32_t f, uint32_t a, uint32_t b, int64_t t, int64_t *h) {
  const struct program *p = v->p;
  uint32_t x = a % p->NX, y = a / p->NX, kind;
  int fresh;
  *h = 0;
  do {
    uint32_t at = y * p->NX + x;
    kind = x != b % p->NX ? 0 : y != b / p->NX ? 1 : 2;
    TRY(put(v, &v->net, (uint64_t)((t + *h) % p->vcpl) << 17 | f << 13 | at << 2 | (kind + 1), &fresh));
    MUST(fresh, "FPGA %u: two messages meet at core %u, %s, cycle %lld of the period (§4)", f, at,
         kind == 0 ? "link x" : kind == 1 ? "link y" : "arrival", (long long)((t + *h) % p->vcpl));
    ++*h;
    if (kind == 0) x = (x + 1) % p->NX;
    else if (kind == 1) y = (y + 1) % p->NY;
  } while (kind != 2);
  return 0;
}

/* a SEND that crosses between a core and the lane: not on the network, and then it arrives where the network does, or at one of the eight ports of the
 * lane (CORSIA-v4 §5). *h: as in route() */
static int cross(struct check *v, uint32_t f, uint32_t b, uint32_t rd, int64_t t, int64_t *h) {
  const struct program *p = v->p;
  const int64_t at = t + p->Sc;
  int fresh;
  *h = p->Sc + 1;
  TRY(put(v, &v->net, (uint64_t)(at % p->vcpl) << 17 | (b == p->cores ? 1u << 16 | rd / V4_LANE_BANK << 2 : b << 2) | f << 13 | 3, &fresh));
  MUST(fresh, "FPGA %u: two messages arrive together at core %u, cycle %lld of the period (CORSIA §9, K8)", f, b, (long long)(at % p->vcpl));
  return 0;
}

/* `slot`: of the lane, which is core number `cores` */
static int one_instruction(struct check *v, uint32_t f, uint32_t c, uint32_t slot, int64_t t, const struct instr *i) {
  struct program *p = v->p;
  struct core *me = v4_core(p, f, c), *to = me;
  const int fast = c == p->cores;
  const int64_t out = t + (fast ? p->Lf : p->L);
  const char *bad = NULL;
  int64_t h = 0;
  uint32_t rd = i->v[F_RD], base;
#define WHERE "core [%u, %u], cycle %lld: "
#define NEED(cond, text) MUST(cond, WHERE "%s", f, c, (long long)t, text)
  for (uint32_t k = F_A; k <= F_D; k++) if (i->present >> k & 1 && i->v[k] >= v4_registers(p, c)) bad = "a register that is not there";
  NEED(!bad, bad);
  NEED(!i->v[F_U], "u = 1 with one Vcycle in flight");
  if (i->op == OP_SEND) {
    const uint32_t b = i->v[F_CORE];
    NEED(b < p->cores + !!p->fast && (to = v4_core(p, f, b))->exists, "SEND to a core that does not exist");
    if (b == p->cores) NEED(!fast && rd < V4_LANE_PORTS * V4_LANE_BANK, "SEND to the lane from itself, or outside the part of the arrivals (K7)");
    else NEED(rd >= p->net && rd < p->R, "SEND outside the part of the network");
    if (fast || b == p->cores) TRY(cross(v, f, b, rd, out, &h));
    else TRY(route(v, f, c, b, out, &h));
  } else if (fast) NEED(!(i->present >> F_RD & 1) || rd / V4_LANE_BANK == V4_LANE_PORTS + slot, "it writes outside the bank of its slot (K4)");
  else if (i->present >> F_RD & 1) NEED(rd < p->net, "an instruction writes in the part of the network");
  NEED((fast && i->op == OP_NOP) || out + h <= p->vcpl, "its effect comes after the end of the period (§2.2)");
  if (i->present >> F_RD & 1) {
    int two = v4_double(p, to, rd);
    NEED(!(to->what[rd] & P_CONSTANT), "it writes a constant (§2.5)");
    base = two ? rd & ~1u : rd;
    if (to->what[base] & (P_STATE | P_OUTPUT)) {
      NEED(!(to->what[base] & P_STATE && to->what[base] & P_WRITTEN), "a place of the state written twice in a cycle (§2.4)");
      to->what[base] |= P_WRITTEN;
      NEED(!two || (rd & 1) == !!(to->what[base] & P_STATE), "it writes the wrong copy of a double place (§2.4)");
    }
  }
  if (i->op == OP_XSEND) {
    int64_t *s = &v->slot[(size_t)f << 16 | i->v[F_SLOT]];
    NEED(!*s, "a slot written twice");
    *s = 1 + t;
    me->x[me->nx++] = (struct xsend){t, i->v[F_SLOT]};
  }
  if (i->op == OP_XRCV) {
    NEED(i->v[F_PLACE] < p->Cp, "a place outside the mailbox");
    if (me->read[i->v[F_PLACE]] == NEVER) me->read[i->v[F_PLACE]] = t;
  }
  if (i->op == OP_LLD || i->op == OP_LST) me->uses_memory = 1;
  return 0;
}

static int instructions_of(struct check *v, uint32_t f, uint32_t c) {
  struct program *p = v->p;
  struct core *me = v4_core(p, f, c);
  int64_t t = 0;
  MUST(me->nwords <= p->P, "core [%u, %u]: %u instructions, more than P", f, c, me->nwords);
  if (!(me->x = v4_new(v->v, &v->v->pool, me->nwords, sizeof *me->x))) return FNXRT_EMEMORY;
  for (uint32_t n = 0; n < me->nwords; n++) {
    struct instr i;
    const char *bad = v4_decode(me->words[n], &i);
    MUST(!bad, WHERE "%s: %016llx", f, c, (long long)t, bad, (unsigned long long)me->words[n]);
    TRY(one_instruction(v, f, c, 0, t, &i));
    t += i.op == OP_NOP ? i.v[F_N] : 1;
  }
  MUST(t <= p->vcpl, "core [%u, %u]: a program of %lld cycles in a period of %lld", f, c, (long long)t, (long long)p->vcpl);
  return 0;
}

static int by_time(const void *a, const void *b) {
  const struct xsend *x = a, *y = b;
  return x->t < y->t ? -1 : x->t > y->t;
}
static int instructions_of_lane(struct check *v, uint32_t f) {
  struct program *p = v->p;
  struct fast_lane *l = &p->lane[f];
  const uint32_t c = p->cores;
  size_t all = 0;
  for (uint32_t s = 0; s < V4_LANE_SLOTS; s++) all += l->slot[s].n;
  if (!(l->core.x = v4_new(v->v, &v->v->pool, all, sizeof *l->core.x))) return FNXRT_EMEMORY;
  for (uint32_t s = 0; s < V4_LANE_SLOTS; s++) {
    int64_t t = 0;
    for (uint32_t n = 0; n < l->slot[s].n; n++) {
      const uint64_t *w = l->slot[s].words + 2 * n;
      struct instr i;
      const char *bad = v4_decode_lane(w, &i);
      MUST(!bad, WHERE "slot %u, %s: %02llx%016llx", f, c, (long long)t, s, bad, (unsigned long long)w[1], (unsigned long long)w[0]);
      TRY(one_instruction(v, f, c, s, t, &i));
      t += i.op == OP_NOP ? i.v[F_N] : 1;
    }
    MUST(t <= p->vcpl, "lane of FPGA %u, slot %u: a program of %lld cycles in a period of %lld", f, s, (long long)t, (long long)p->vcpl);
  }
  if (l->core.nx) qsort(l->core.x, l->core.nx, sizeof *l->core.x, by_time);             /* they were in order only inside each slot */
  for (uint32_t k = 1; k < l->core.nx; k++) MUST(l->core.x[k - 1].t < l->core.x[k].t, "lane of FPGA %u: two XSENDs at cycle %lld (K12)", f, (long long)l->core.x[k].t);
  return 0;
}

/* §2.4, after all the instructions: a double place is written in every cycle, and whoever writes the master writes every copy */
static int written(struct check *v) {
  struct program *p = v->p;
  uint32_t i = 0;
  for (uint32_t n = 0; n < p->F * (p->cores + 1); n++) {
    const uint32_t at = n % (p->cores + 1);
    const struct core *c = v4_core(p, n / (p->cores + 1), at);
    for (uint32_t r = 0; c->exists && r < v4_registers(p, at); r++) {
      uint32_t w = c->what[r];
      if (w & (P_STATE | P_OUTPUT))
        MUST(w & P_WRITTEN || (!v4_double(p, c, r) && w & (P_STATE | P_CONSTANT)), "core [%u, %u]: nobody writes the place %u (§2.4)", n / (p->cores + 1), at, r);
    }
  }
  for (uint32_t k = fnx_json_child(D, fnx_json_find(D, 0, "registri")); k; k = N(k).next, i++) {
    const struct one_name *x = &p->reg.x[i];
    uint32_t master = fnx_json_child(D, fnx_json_find(D, k, "padrone"));
    for (uint32_t l = fnx_json_child(D, fnx_json_find(D, k, "copie")); l; l = N(l).next)
      for (uint32_t a = fnx_json_child(D, l), b = master; a; a = N(a).next, b = N(b).next) {
        struct core *ca, *cb;
        uint32_t ra, rb;
        TRY(one_place(v, a, x->s, 0, &ca, &ra));
        TRY(one_place(v, b, x->s, 0, &cb, &rb));
        MUST(!(ca->what[ra] & P_WRITTEN) == !(cb->what[rb] & P_WRITTEN), "%.100s: a copy and the master are not written together (§2.4)", x->s);
        MUST(ca->init[ra] == cb->init[rb], "%.100s: a copy does not start from the value of the master (§8)", x->s);
      }
    for (uint32_t b = master, q = 0; b; b = N(b).next, q++) {
      struct core *c;
      uint32_t r, top = x->w - 16 * q;
      TRY(one_place(v, b, x->s, 0, &c, &r));
      MUST(top >= 16 || !(c->init[r] >> top), "%.100s: it starts with bits set above its width", x->s);
    }
  }
  i = 0;
  for (uint32_t k = fnx_json_child(D, fnx_json_find(D, 0, "uscite")); k; k = N(k).next, i++) {     /* an output that is a constant */
    const struct one_name *x = &p->out.x[i];
    uint32_t q = 0;
    for (uint32_t b = fnx_json_child(D, fnx_json_find(D, k, "parole")); b; b = N(b).next, q++) {
      struct core *c;
      uint32_t r, top = x->w - 16 * q;
      TRY(one_place(v, b, x->s, 0, &c, &r));
      MUST(top >= 16 || c->what[r] & P_WRITTEN || !(c->init[r] >> top), "%.100s: it is always the same, with bits set above its width", x->s);
    }
  }
  return 0;
}

/* ---- batches (§5.1, §5.2) ---- */
static int end_of_batch(struct check *v, uint32_t b, const char *key, uint32_t *x) {
  uint32_t i = fnx_json_find(D, b, key);
  if (i && N(i).type == J_TEXT && !strcmp(D->t + N(i).v.text, "host")) return *x = V4_HOST, 0;
  return number32(v, i, "an end of a batch", 0, (int64_t)v->p->F - 1, x);
}

static int one_entry(struct check *v, uint32_t n, struct batch *b, uint32_t i, struct entry *e, int64_t *last, uint32_t *carried) {
  static const char *const key[] = {"stato", "ingresso", NULL, "uscita"};
  struct program *p = v->p;
  uint32_t mail = fnx_json_find(D, i, "posti");
  int to_core = b->type == T_STATE || b->type == T_INPUT;
  MUST(N(i).type == J_OBJECT, "batch %u: an entry is an object", n);
  MUST(!mail == !to_core, "batch %u: places in the mailbox are for state and inputs, and only for them", n);
  e->slot = NOBODY;
  if (b->type != T_INPUT) {
    int64_t t;
    size_t s;
    TRY(number32(v, fnx_json_find(D, i, "casella"), "slot of an entry", 0, 0xffff, &e->slot));
    s = (size_t)b->from << 16 | e->slot;
    t = v->slot[s] - 1;
    MUST(t >= 0, "batch %u: nobody writes slot %u", n, e->slot);
    MUST(v->used[s] != 1 + n, "batch %u: slot %u appears twice", n, e->slot);
    v->used[s] = 1 + n;
    if (t + p->L > *last) *last = t + p->L;
    if (t < b->first) b->first = t;
  }
  if (to_core) {
    TRY(list(v, mail, "posti"));
    e->nm = N(mail).n;
    if (!(e->m = v4_new(v->v, &v->v->pool, e->nm, sizeof *e->m))) return FNXRT_EMEMORY;
    mail = fnx_json_child(D, mail);
    for (struct mail *m = e->m; mail; mail = N(mail).next, m++) {
      struct core *c;
      TRY(pair(v, mail, "a place in a mailbox", p->cores, p->Cp, &m->core, &m->place));
      c = v4_core(p, b->to, m->core);
      MUST(c->exists && !c->filled[m->place], "batch %u: place [%u, %u] %s", n, m->core, m->place, c->exists ? "already filled" : "of a core that does not exist");
      c->filled[m->place] = 1;
      MUST(b->deadline <= c->read[m->place], "batch %u: needed after cycle %lld, when an XRCV reads it (§5.2)", n, (long long)c->read[m->place]);
    }
  }
  if (b->type != T_STOP) {
    struct names *t = b->type == T_STATE ? &p->reg : b->type == T_INPUT ? &p->in : &p->out;
    uint32_t what = fnx_json_find(D, i, key[b->type]), k = what ? fnx_json_child(D, what) : 0;
    struct one_name *x;
    MUST(what && N(what).type == J_LIST && N(what).n == 2 && N(k).type == J_TEXT, "batch %u: an entry carries [name, word]", n);
    MUST((x = find_name(t, D->t + N(k).v.text)) != NULL, "batch %u: there is no %s %.100s", n, key[b->type], D->t + N(k).v.text);
    e->name = x->i;
    TRY(number32(v, N(k).next, "word of an entry", 0, (int64_t)x->words - 1, &e->word));
    if (carried) carried[x->off + e->word]++;
  }
  return 0;
}

static int one_batch(struct check *v, uint32_t n, uint32_t i, uint32_t *in, uint32_t *out) {
  static const char *const type[] = {"stato", "ingresso", "fermata", "uscita"};
  struct program *p = v->p;
  struct batch *b = &p->b[n];
  uint32_t t = fnx_json_find(D, i, "tipo"), l = fnx_json_find(D, i, "voci"), k = 0;
  int64_t last = -1;
  MUST(t && N(t).type == J_TEXT, "batch %u: tipo is missing", n);
  while (k < 4 && strcmp(type[k], D->t + N(t).v.text)) k++;
  MUST(k < 4, "batch %u: there is no type %.40s", n, D->t + N(t).v.text);
  b->type = k;
  TRY(list(v, l, "voci"));
  MUST(N(l).n, "batch %u is empty", n);
  TRY(end_of_batch(v, i, "da", &b->from));
  TRY(end_of_batch(v, i, "a", &b->to));
  MUST((b->from == V4_HOST) == (k == T_INPUT) && (k == T_STOP || (b->to == V4_HOST) == (k == T_OUTPUT)), "batch %u: wrong ends for its type", n);
  if (k == T_STATE || k == T_INPUT) TRY(number(v, fnx_json_find(D, i, "scadenza"), "scadenza", 0, p->vcpl - 1, &b->deadline));
  b->n = N(l).n;
  b->rows = (b->n + V4_ROW - 1) / V4_ROW;
  b->first = NEVER;
  if (!(b->e = v4_new(v->v, &v->v->pool, b->n, sizeof *b->e))) return FNXRT_EMEMORY;
  l = fnx_json_child(D, l);
  for (struct entry *e = b->e; l; l = N(l).next, e++) TRY(one_entry(v, n, b, l, e, &last, k == T_INPUT ? in : k == T_OUTPUT ? out : NULL));
  if (k == T_STATE) {
    MUST(b->from != b->to, "batch %u: from an FPGA to itself", n);
    MUST(last + p->X <= p->vcpl + b->deadline, "batch %u: needed before it can arrive (§5.4)", n);
  }
  if (k == T_STOP) {
    MUST(b->n == 1, "batch %u: the word of the conditions is one", n);
    MUST(last + p->X <= p->vcpl, "batch %u: the word of the conditions arrives after the end of the cycle", n);
  }
  return 0;
}

static int batches(struct check *v) {
  struct program *p = v->p;
  uint32_t l = fnx_json_find(D, 0, "lotti"), n = 0, stops = 0, seen = 0, from = 0, slot = 0, *in, *out;
  size_t nin = 0, nout = 0;
  TRY(list(v, l, "lotti"));
  p->nb = N(l).n;
  for (uint32_t i = 0; i < p->in.n; i++) { p->in.x[i].off = nin; nin += p->in.x[i].words; }         /* `off` counts the words of 16 bits */
  for (uint32_t i = 0; i < p->out.n; i++) { p->out.x[i].off = nout; nout += p->out.x[i].words; }    /* until the end of this function */
  if (!(p->b = v4_new(v->v, &v->v->pool, p->nb, sizeof *p->b)) || !(in = v4_new(v->v, &v->v->pool, nin, 4)) || !(out = v4_new(v->v, &v->v->pool, nout, 4)) ||
      !(p->arrives = v4_new(v->v, &v->v->pool, p->out.n, 1)) || !(p->unused = v4_new(v->v, &v->v->pool, nin, sizeof *p->unused))) return FNXRT_EMEMORY;
  for (uint32_t i = fnx_json_child(D, l); i; i = N(i).next, n++) {
    const struct batch *b = &p->b[n];
    TRY(one_batch(v, n, i, in, out));
    if (b->type != T_STOP) continue;
    MUST(!stops || (b->from == from && b->e->slot == slot), "the conditions are born in more than one slot (§5.1)");
    MUST(!(seen >> (b->to == V4_HOST ? 8 : b->to) & 1), "the conditions go twice to the same place");
    from = b->from;
    slot = b->e->slot;
    seen |= 1u << (b->to == V4_HOST ? 8 : b->to);
    stops++;
  }
  MUST(!stops || stops == p->F + 1, "the conditions must go to every FPGA and to the host");
  p->has_stop = stops > 0;
  for (size_t s = 0; s < (size_t)p->F << 16; s++) MUST(!v->slot[s] || v->used[s], "FPGA %u: slot %u is written but is in no batch", (uint32_t)(s >> 16), (uint32_t)(s & 0xffff));
  for (uint32_t k = 0; k < p->F * p->cores; k++)
    for (uint32_t q = 0; p->core[k].exists && q < p->Cp; q++)
      MUST(p->core[k].read[q] == NEVER || p->core[k].filled[q], "core [%u, %u]: an XRCV of place %u, which no batch fills", k / p->cores, k % p->cores, q);
  for (uint32_t i = 0; i < p->out.n; i++) {
    const struct one_name *x = &p->out.x[i];
    p->arrives[i] = out[x->off] == 1;
    for (uint32_t q = 0; q < x->words; q++) MUST(out[x->off + q] <= 1 && out[x->off + q] == out[x->off], "output %.100s: words missing or repeated in the batches (§8)", x->s);
  }
  for (uint32_t i = 0; i < p->in.n; i++)
    for (uint32_t q = 0; q < p->in.x[i].words; q++) if (!in[p->in.x[i].off + q]) p->unused[p->nunused++] = (struct unused){i, q};
  nin = nout = 0;
  for (uint32_t i = 0; i < p->in.n; i++) { p->in.x[i].off = nin; nin += (p->in.x[i].w + 31) / 32; }
  for (uint32_t i = 0; i < p->out.n; i++)       /* only those that arrive have a place in the data of the bench */
    if (p->arrives[i]) { p->out.x[i].off = nout; nout += (p->out.x[i].w + 31) / 32; }
  return 0;
}

/* the mailboxes of the state start from the value of the register (§8) */
static int starting_mail(struct check *v) {
  struct program *p = v->p;
  uint32_t i = 0;
  struct { uint16_t *x; } *value;
  if (!(value = v4_new(v->v, &v->v->pool, p->reg.n, sizeof *value))) return FNXRT_EMEMORY;
  for (uint32_t k = fnx_json_child(D, fnx_json_find(D, 0, "registri")); k; k = N(k).next, i++) {
    uint32_t q = 0;
    if (!(value[i].x = v4_new(v->v, &v->v->pool, p->reg.x[i].words, 2))) return FNXRT_EMEMORY;
    for (uint32_t b = fnx_json_child(D, fnx_json_find(D, k, "padrone")); b; b = N(b).next) {
      struct core *c;
      uint32_t r;
      TRY(one_place(v, b, p->reg.x[i].s, 0, &c, &r));
      value[i].x[q++] = c->init[r];
    }
  }
  for (uint32_t n = 0; n < p->nb; n++)
    for (uint32_t e = 0; p->b[n].type == T_STATE && e < p->b[n].n; e++) {
      const struct entry *x = &p->b[n].e[e];
      for (uint32_t m = 0; m < x->nm; m++)
        MUST(v4_core(p, p->b[n].to, x->m[m].core)->mail[x->m[m].place] == value[x->name].x[x->word],
             "%.100s: a mailbox does not start from the value of the register (§8)", p->reg.x[x->name].s);
    }
  return 0;
}

/* the core of `at`, a memory or a piece of one, must have been built with a memory */
static int memory_in(struct check *v, uint32_t at) {
  uint32_t f, c;
  TRY(number32(v, fnx_json_find(D, at, "fpga"), "memorie, fpga", 0, (int64_t)v->p->F - 1, &f));
  TRY(number32(v, fnx_json_find(D, at, "core"), "memorie, core", 0, (int64_t)v->p->cores - 1, &c));
  v4_core(v->p, f, c)->uses_memory = 1;
  return 0;
}

static int all(struct check *v, const uint64_t *instructions, size_t n) {
  struct program *p = v->p;
  uint32_t l = fnx_json_find(D, 0, "core");
  TRY(parameters(v));
  if (!(p->core = v4_new(v->v, &v->v->pool, (size_t)p->F * p->cores, sizeof *p->core)) || !(p->lane = v4_new(v->v, &v->v->pool, p->F, sizeof *p->lane))) return FNXRT_EMEMORY;
  if (!(v->slot = calloc((size_t)p->F << 16, sizeof *v->slot)) || !(v->used = calloc((size_t)p->F << 16, sizeof *v->used)))
    return v4_fail(v->v, FNXRT_EMEMORY, "host memory exhausted");
  TRY(list(v, l, "core"));
  for (l = fnx_json_child(D, l); l; l = N(l).next) TRY(read_core(v, l, instructions, n));
  l = p->fast ? fnx_json_find(D, 0, "corsie") : 0;
  for (l = l ? fnx_json_child(D, l) : 0; l; l = N(l).next) TRY(read_lane(v, l));
  TRY(read_names(v, "registri", &p->reg));
  TRY(read_names(v, "ingressi", &p->in));
  TRY(read_names(v, "uscite", &p->out));
  TRY(map(v));
  for (uint32_t f = 0; f < p->F; f++) {
    for (uint32_t c = 0; c < p->cores; c++) if (v4_core(p, f, c)->exists) TRY(instructions_of(v, f, c));
    if (p->lane[f].core.exists) TRY(instructions_of_lane(v, f));
    if (p->fast) TRY(v4_in_flight(v->v, f));
  }
  TRY(written(v));
  TRY(batches(v));
  TRY(starting_mail(v));
  l = fnx_json_find(D, 0, "memorie");           /* checked by the core: here one only looks at who must have a memory */
  for (l = fnx_json_child(D, l); l; l = N(l).next) {
    const uint32_t pieces = fnx_json_find(D, l, "pezzi");                       /* a memory bigger than a core: each piece is in a core of its own */
    if (!pieces) TRY(memory_in(v, l));
    else for (uint32_t k = fnx_json_child(D, pieces); k; k = N(k).next) TRY(memory_in(v, k));
  }
  return 0;
}

int v4_check(fnx_v4 *x, const struct fnx_json *doc, const uint64_t *instructions, size_t n) {
  struct check v = {.v = x, .doc = doc, .p = &x->p};
  int e = all(&v, instructions, n);
  free(v.slot);
  free(v.used);
  free(v.net.x);
  return e;
}
