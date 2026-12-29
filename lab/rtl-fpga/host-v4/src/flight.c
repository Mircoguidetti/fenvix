/* With isa 5 (docs/rtl-fpga/corsia-v4/CORSIA-v4.md §9) the rules about an instruction and the one before it on the same register are checked here, for every
 * core and for the lane:
 *   K5    the slots that read the same bank through the same field in the same cycle read the same register
 *   K9    nobody writes or reads a register while a write of it is on its way
 *   K10   a carry is read after an instruction that leaves one, in the same period
 * No table is as long as the period, which in a document may be any number. */
#include <stdlib.h>
#include "internal.h"
#include "isa_table.h"

#define MUST(cond, ...) do { if (!(cond)) return v4_fail(v, FNXRT_EPROGRAM, __VA_ARGS__); } while (0)
#define BANKS (V4_LANE_PORTS + V4_LANE_SLOTS)

struct cursor { uint32_t c, slot, n; int64_t t, next; struct instr i; };        /* an instruction of FPGA f, and when it leaves */
struct written { int64_t t, seen; int carry; };                                 /* it leaves at t, is read from `seen` on */
struct access { uint64_t where; uint32_t reg; };                                /* where: cycle, bank and field */

/* the next instruction that is not a NOP; 0 if there is none. All the words have already been decoded once. From {0} */
static int next(const struct program *p, uint32_t f, struct cursor *x) {
  while (x->c <= p->cores) {
    const struct core *k = v4_core(p, f, x->c);
    const int fast = x->c == p->cores;
    if (x->n < (fast ? p->lane[f].slot[x->slot].n : k->nwords)) {
      if (fast) (void)v4_decode_lane(p->lane[f].slot[x->slot].words + 2 * x->n, &x->i);
      else (void)v4_decode(k->words[x->n], &x->i);
      x->n++;
      x->t = x->next;
      x->next += x->i.op == OP_NOP ? x->i.v[F_N] : 1;
      if (x->i.op != OP_NOP) return 1;
      continue;
    }
    x->n = 0;
    x->next = 0;
    if (!fast || ++x->slot == V4_LANE_SLOTS) x->c++;
  }
  return 0;
}

/* registers of all the cores and then of the lane */
static size_t number_of(uint32_t c, uint32_t r) { return (size_t)c * V4_REGISTERS + r; }
static int writes(const struct cursor *x) { return x->i.present >> F_RD & 1; }
static size_t target(const struct cursor *x) { return number_of(x->i.op == OP_SEND ? x->i.v[F_CORE] : x->c, x->i.v[F_RD]); }
static int64_t seen_from(const struct program *p, const struct cursor *x) {
  const uint32_t a = x->c, b = x->i.v[F_CORE], NX = p->NX, NY = p->NY;
  const int64_t out = x->t + (a == p->cores ? p->Lf : p->L);
  if (x->i.op != OP_SEND) return out;
  if (a == p->cores || b == p->cores) return out + p->Sc + 1;
  return out + (b % NX + NX - a % NX) % NX + (b / NX + NY - a / NX) % NY + 1;
}
static int by_time(const void *a, const void *b) {
  const struct written *x = a, *y = b;
  return x->t < y->t ? -1 : x->t > y->t;
}
static int by_where(const void *a, const void *b) {
  const struct access *x = a, *y = b;
  return x->where < y->where ? -1 : x->where > y->where;
}

/* the writes of each register together: those of register q are w[from[q]] .. w[from[q + 1] - 1], in order of cycle */
static int all_writes(fnx_v4 *v, struct pool *pool, uint32_t f, uint32_t **from, struct written **w) {
  const struct program *p = &v->p;
  const size_t registers = number_of(p->cores, V4_LANE_REGISTERS);
  uint32_t *at;
  size_t n = 0;
  if (!(*from = v4_new(v, pool, registers + 2, sizeof **from))) return FNXRT_EMEMORY;
  at = *from + 1;                               /* at[q] is where the next write of q goes: at the end the beginning of q + 1 */
  for (struct cursor x = {0}; next(p, f, &x);) if (writes(&x)) at[target(&x) + 1]++, n++;
  for (size_t q = 1; q <= registers; q++) at[q] += at[q - 1];
  if (!(*w = v4_new(v, pool, n, sizeof **w))) return FNXRT_EMEMORY;
  for (struct cursor x = {0}; next(p, f, &x);)
    if (writes(&x)) (*w)[at[target(&x)]++] = (struct written){x.t, seen_from(p, &x), x.i.op == OP_ADD || x.i.op == OP_ADDC || x.i.op == OP_SUB || x.i.op == OP_SUBB};
  for (size_t q = 0; q < registers; q++) {
    const uint32_t first = (*from)[q], end = (*from)[q + 1];
    if (end - first > 1) qsort(*w + first, end - first, sizeof **w, by_time);
    for (uint32_t k = first + 1; k < end; k++)
      MUST((*w)[k - 1].seen <= (*w)[k].t, "FPGA %u: at cycle %lld a write of register number %zu while another one is on its way (K9)", f, (long long)(*w)[k].t, q);
  }
  return 0;
}

static int check(fnx_v4 *v, struct pool *pool, uint32_t f) {
  const struct program *p = &v->p;
  uint32_t *from;
  struct written *w;
  struct access *a;
  size_t na = 0;
  TRY(all_writes(v, pool, f, &from, &w));
  for (uint32_t s = 0; s < V4_LANE_SLOTS; s++) na += 4 * (size_t)p->lane[f].slot[s].n;
  if (!(a = v4_new(v, pool, na, sizeof *a))) return FNXRT_EMEMORY;
  na = 0;
  for (struct cursor x = {0}; next(p, f, &x);)
    for (uint32_t k = F_A; k <= F_D; k++) {
      const uint32_t r = x.i.v[k], carry = (x.i.op == OP_GETC && k == F_A) || ((x.i.op == OP_ADDC || x.i.op == OP_SUBB) && k == F_C);
      size_t low, high;
      if (!(x.i.present >> k & 1)) continue;
      low = from[number_of(x.c, r)];
      for (high = from[number_of(x.c, r) + 1]; low < high;) {   /* the first write that does not leave before it */
        const size_t mid = low + (high - low) / 2;
        if (w[mid].t < x.t) low = mid + 1; else high = mid;
      }
      const struct written *last = low > from[number_of(x.c, r)] ? &w[low - 1] : NULL;
      MUST(!last || last->seen <= x.t, "core [%u, %u], cycle %lld: it reads register %u with a write on its way (K9)", f, x.c, (long long)x.t, r);
      MUST(!carry || (last && last->carry), "core [%u, %u], cycle %lld: the carry of register %u, which no sum has left there (K10)", f, x.c, (long long)x.t, r);
      if (x.c == p->cores) a[na++] = (struct access){((uint64_t)x.t * BANKS + r / V4_LANE_BANK) * 8 + k, r};
    }
  if (na) qsort(a, na, sizeof *a, by_where);
  for (size_t i = 1; i < na; i++)
    MUST(a[i - 1].where != a[i].where || a[i - 1].reg == a[i].reg, "lane of FPGA %u, cycle %llu: registers %u and %u of the same bank through the same field (K5)", f,
         (unsigned long long)(a[i].where / 8 / BANKS), a[i - 1].reg, a[i].reg);
  return 0;
}

int v4_in_flight(fnx_v4 *v, uint32_t f) {
  struct pool pool = {NULL};
  int e = check(v, &pool, f);
  v4_free_pool(&pool);
  return e;
}
