/* Derived registers (ISA v4 §6.3): the FNX-IR operations on the host and the recomputation after a deposit. */
#include "internal.h"
#include <string.h>

/* same table as fase1/fnxir/ops.py, without memr: in the cones a read is another derived register */
enum { AND, OR, XOR, ADD, SUB, MUL, DIVU, DIVS, MODU, MODS, SHL, SHRU, SHRS, EQ, NE, ULT, ULE, UGT, UGE, SLT, SLE, SGT, SGE,
       MUX, EXTRACT, CONCAT, REPL, CONST, OP_COUNT };
static const struct { char name[8]; int args, rule; } OPS[OP_COUNT] = {
  {"and", 2, RULE_SAME}, {"or", 2, RULE_SAME}, {"xor", 2, RULE_SAME}, {"add", 2, RULE_SAME},
  {"sub", 2, RULE_SAME}, {"mul", 2, RULE_SAME}, {"divu", 2, RULE_SAME}, {"divs", 2, RULE_SAME},
  {"modu", 2, RULE_SAME}, {"mods", 2, RULE_SAME}, {"shl", 2, RULE_SHIFT}, {"shru", 2, RULE_SHIFT},
  {"shrs", 2, RULE_SHIFT}, {"eq", 2, RULE_COMPARE}, {"ne", 2, RULE_COMPARE}, {"ult", 2, RULE_COMPARE},
  {"ule", 2, RULE_COMPARE}, {"ugt", 2, RULE_COMPARE}, {"uge", 2, RULE_COMPARE}, {"slt", 2, RULE_SIGNED},
  {"sle", 2, RULE_SIGNED}, {"sgt", 2, RULE_SIGNED}, {"sge", 2, RULE_SIGNED}, {"mux", 3, RULE_MUX},
  {"extract", 1, RULE_SLICE}, {"concat", -1, RULE_CONCAT}, {"repl", 1, RULE_REPL}, {"const", 0, RULE_CONST}};

int fnx_op_find(const char *name) {
  for (int i = 0; i < OP_COUNT; i++)
    if (!strcmp(name, OPS[i].name)) return i;
  return -1;
}
int fnx_op_args(int op) { return OPS[op].args; }
int fnx_op_rule(int op) { return OPS[op].rule; }
size_t fnx_op_scratch(uint32_t w) { return 4 * ((size_t)words32(w) + 1); }

static void trim(uint32_t *d, uint32_t w) {
  if (w % 32) d[w / 32] &= (1u << w % 32) - 1;
}
static int sign(const uint32_t *a, uint32_t w) { return a[(w - 1) / 32] >> (w - 1) % 32 & 1; }

/* unsigned comparison of numbers whose widths may differ: -1, 0, 1 */
static int compare(const uint32_t *a, uint32_t na, const uint32_t *b, uint32_t nb) {
  for (uint32_t i = na > nb ? na : nb; i--;) {
    uint32_t x = i < na ? a[i] : 0, y = i < nb ? b[i] : 0;
    if (x != y) return x < y ? -1 : 1;
  }
  return 0;
}
/* d = a + (b ^ negate) + negate */
static void sum(uint32_t *d, const uint32_t *a, const uint32_t *b, int negate, uint32_t w) {
  uint64_t r = (uint64_t)negate;
  uint32_t m = negate ? UINT32_MAX : 0;
  for (uint32_t i = 0; i < words32(w); i++) {
    r += (uint64_t)(a ? a[i] : 0) + (b[i] ^ m);
    d[i] = (uint32_t)r;
    r >>= 32;
  }
  trim(d, w);
}

void fnx_extract(uint32_t *d, const uint32_t *a, uint32_t bit, uint32_t w) {
  uint32_t q = bit / 32, s = bit % 32, n = words32(w), last_word = (uint32_t)(((uint64_t)bit + w - 1) / 32);
  for (uint32_t i = 0; i < n; i++) d[i] = a[q + i] >> s | (s && q + i < last_word ? a[q + i + 1] << (32 - s) : 0);
  trim(d, w);
}
void fnx_insert(uint32_t *d, const uint32_t *a, uint32_t bit, uint32_t w) {
  for (uint32_t i = 0; i < w;) {                /* up to the nearest boundary, in d or in a */
    uint32_t p = bit + i, n = 32 - (p % 32 > i % 32 ? p % 32 : i % 32), m;
    if (n > w - i) n = w - i;
    m = (n == 32 ? UINT32_MAX : (1u << n) - 1);
    d[p / 32] = (d[p / 32] & ~(m << p % 32)) | (a[i / 32] >> i % 32 & m) << p % 32;
    i += n;
  }
}

/* unsigned quotient and remainder, one bit at a time; r has one extra word */
static void divide(uint32_t *q, uint32_t *r, const uint32_t *a, const uint32_t *b, uint32_t w) {
  uint32_t n = words32(w);
  memset(q, 0, 4 * (size_t)n);
  memset(r, 0, 4 * ((size_t)n + 1));
  for (uint32_t i = w; i--;) {
    for (uint32_t k = n; k; k--) r[k] = r[k] << 1 | r[k - 1] >> 31;
    r[0] = r[0] << 1 | (a[i / 32] >> i % 32 & 1);
    if (compare(r, n + 1, b, n) >= 0) {
      uint64_t p = 1;
      for (uint32_t k = 0; k < n; k++) {        /* the extra word is only set at the last bit: after that it is not needed */
        p += (uint64_t)r[k] + ~b[k];
        r[k] = (uint32_t)p;
        p >>= 32;
      }
      q[i / 32] |= 1u << i % 32;
    }
  }
}

static void division(int op, uint32_t w, const uint32_t *a, const uint32_t *b, uint32_t *d, uint32_t *scratch) {
  uint32_t n = words32(w), *x = scratch, *y = x + n + 1, *q = y + n + 1, *r = q + n + 1;
  int s = op == DIVS || op == MODS, remainder = op == MODU || op == MODS, sa = s && sign(a, w), sb = s && sign(b, w);
  size_t bytes = 4 * (size_t)n;
  memset(d, 0, bytes);
  if (!compare(b, n, d, n)) return;             /* by 0: 0, like ops.py */
  if (sa) sum(x, NULL, a, 1, w);
  else memcpy(x, a, bytes);
  if (sb) sum(y, NULL, b, 1, w);
  else memcpy(y, b, bytes);
  /* minimum / -1 at 32 and 64 bits: 0, like Verilator (ops.py). x is the minimum only if it stays negative after the sign change */
  if ((w == 32 || w == 64) && sa && sb && sign(x, w)) {
    d[0] = 1;
    if (!compare(y, n, d, n)) {
      d[0] = 0;
      return;
    }
  }
  divide(q, r, x, y, w);
  if (remainder ? sa : sa != sb) sum(d, NULL, remainder ? r : q, 1, w);
  else memcpy(d, remainder ? r : q, bytes);
}

static void shift(int op, uint32_t w, const uint32_t *a, const uint32_t *b, uint32_t wb, uint32_t *d) {
  uint32_t n = words32(w), k = b[0], q, s, fill = op == SHRS && sign(a, w) ? UINT32_MAX : 0;
  for (uint32_t i = 1; i < words32(wb); i++)
    if (b[i]) k = w;
  if (k > w) k = w;
  q = k / 32;
  s = k % 32;
  if (op == SHL) {
    for (uint32_t i = 0; i < n; i++)
      d[i] = i < q ? 0 : a[i - q] << s | (s && i > q ? a[i - q - 1] >> (32 - s) : 0);
  } else {
    for (uint32_t i = 0; i < n; i++) {
      uint32_t x[2];
      for (uint32_t z = 0; z < 2; z++) {        /* words q + i and q + i + 1 of sign-extended a */
        uint64_t p = (uint64_t)q + i + z;
        x[z] = p < n ? a[p] : fill;
        if (p == n - 1 && w % 32) x[z] |= fill << w % 32;
      }
      d[i] = x[0] >> s | (s ? x[1] << (32 - s) : 0);
    }
  }
  if (k == w && op != SHRS) memset(d, 0, 4 * (size_t)n);
  trim(d, w);
}

void fnx_op(int op, uint32_t w, const uint32_t *const *a, const uint32_t *wa, uint32_t i0, uint32_t *d, uint32_t *scratch) {
  uint32_t n = words32(w);
  int c;
  switch (op) {
  case AND: for (uint32_t i = 0; i < n; i++) d[i] = a[0][i] & a[1][i]; break;
  case OR: for (uint32_t i = 0; i < n; i++) d[i] = a[0][i] | a[1][i]; break;
  case XOR: for (uint32_t i = 0; i < n; i++) d[i] = a[0][i] ^ a[1][i]; break;
  case ADD: sum(d, a[0], a[1], 0, w); break;
  case SUB: sum(d, a[0], a[1], 1, w); break;
  case MUL:
    memset(d, 0, 4 * (size_t)n);
    for (uint32_t i = 0; i < n; i++) {
      uint64_t r = 0;
      for (uint32_t k = 0; i + k < n; k++) {
        r += (uint64_t)a[0][i] * a[1][k] + d[i + k];
        d[i + k] = (uint32_t)r;
        r >>= 32;
      }
    }
    trim(d, w);
    break;
  case DIVU: case DIVS: case MODU: case MODS: division(op, w, a[0], a[1], d, scratch); break;
  case SHL: case SHRU: case SHRS: shift(op, w, a[0], a[1], wa[1], d); break;
  case MUX: memcpy(d, a[a[0][0] ? 1 : 2], 4 * (size_t)n); break;
  case EXTRACT:                                 /* a ["k"] argument may be shorter: there are zeros above it */
    memset(d, 0, 4 * (size_t)n);
    if (i0 < wa[0]) fnx_extract(d, a[0], i0, w < wa[0] - i0 ? w : wa[0] - i0);
    break;
  case REPL:
    for (uint32_t p = 0; p < w; p += wa[0]) fnx_insert(d, a[0], p, wa[0]);
    trim(d, w);
    break;
  default:                                      /* comparisons */
    c = compare(a[0], words32(wa[0]), a[1], words32(wa[1]));
    if (op >= SLT && op <= SGE && sign(a[0], wa[0]) != sign(a[1], wa[1])) c = sign(a[0], wa[0]) ? -1 : 1;
    d[0] = op == EQ ? !c : op == NE ? c != 0 : op == ULT || op == SLT ? c < 0 : op == ULE || op == SLE ? c <= 0
         : op == UGT || op == SGT ? c > 0 : c >= 0;
  }
}

/* the address of a derived register, from the registers in the cache. Returns a pointer into calc or into the constants */
static const uint32_t *address(fnxrt *rt, const struct derived *x) {
  const uint32_t *base[2] = {rt->calc, rt->constants};
  uint32_t *scratch = rt->calc + rt->ncalc;
  for (size_t i = x->fetch; i < x->fetch + x->nfetch; i++) {
    const struct fetch *p = &rt->fetch[i];
    fnx_extract(rt->calc + p->off, rt->cache + p->cache, p->bit, p->w);
  }
  for (size_t i = x->nodes; i < x->nodes + x->nnodes; i++) {
    const struct node *z = &rt->nodes[i];
    if (OPS[z->op].rule == RULE_CONCAT) {       /* any number of arguments; the first one holds the high bits */
      uint32_t p = 0;
      for (uint32_t k = z->nargs; k--;) {
        const struct arg *g = &rt->args[z->args + k];
        fnx_insert(rt->calc + z->off, base[g->is_const] + g->off, p, g->w);
        p += g->w;
      }
      trim(rt->calc + z->off, z->w);
    } else if (OPS[z->op].rule != RULE_CONST) {
      const uint32_t *a[3];
      uint32_t wa[3];
      for (uint32_t k = 0; k < z->nargs; k++) {
        const struct arg *g = &rt->args[z->args + k];
        a[k] = base[g->is_const] + g->off;
        wa[k] = g->w;
      }
      fnx_op(z->op, z->w, a, wa, z->i0, rt->calc + z->off, scratch);
    }
  }
  return base[x->addr.is_const] + x->addr.off;
}

/* Redoes all the derived registers by reading the machine. `read` has the registers that the cones need, `write` the places of the
 * derived ones, both with their values in the cache. One level at a time: in a chain the second uses the first already redone (ISA §6.3). */
int fnx_recompute(fnxrt *rt, struct list *read, struct list *write) {
  int e;
  if (!rt->nder) return 0;
  memset(rt->cache, 0, 4 * rt->ncache);
  if ((e = fnx_read_list(rt, read, rt->cache))) return e;
  for (size_t i = 0; i < rt->nused; i++) {
    const struct chip_reg *r = &rt->reg[rt->used[i]];
    if ((e = fnx_check_width(rt, rt->cache + r->cache, r->w, r->name))) return e;
  }
  for (size_t i = 0, end; i < rt->nder; i = end) {
    uint32_t level = rt->der[rt->order[i]].level;
    rt->lmem.n = 0;
    for (end = i; end < rt->nder && rt->der[rt->order[end]].level == level; end++) {
      const struct derived *x = &rt->der[rt->order[end]];
      const struct memory *m = &rt->mem[x->mem];
      const uint32_t *addr = address(rt, x);
      if (compare(addr, words32(x->addr.w), &m->entries, 1) < 0) /* otherwise: outside the memory, it is 0 */
        for (uint32_t q = 0; q < m->wpe; q++) {
          struct piece at = fnx_word(m, addr[0], q);
          rt->lmem.x[rt->lmem.n++] = (struct access){at.f, at.a, 2 * rt->reg[x->reg].cache + q};
        }
    }
    if ((e = fnx_read_list(rt, &rt->lmem, rt->cache))) return e;
    for (size_t k = i; k < end; k++) {
      const struct chip_reg *r = &rt->reg[rt->der[rt->order[k]].reg];
      if ((e = fnx_check_width(rt, rt->cache + r->cache, r->w, r->name))) return e;
    }
  }
  return fnx_write_list(rt, write, rt->cache);
}
