/* The state by name with the engine stopped (ISA v4 §6): read, deposit, snapshot, restore and the snapshot file. */
#include "internal.h"
#include "sha256.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ---- lists of places ---- */
static int room(fnxrt *rt, struct list *l, size_t extra) {
  if (l->n + extra > l->cap) {
    size_t cap = 2 * (l->n + extra);
    struct access *x = realloc(l->x, cap * sizeof *x);
    if (!x) return fnx_no_memory(rt);
    l->x = x;
    l->cap = cap;
  }
  return 0;
}

/* the physical place in cycle k */
static fnx_place physical(fnxrt *rt, fnx_place p, uint64_t k) {
  uint32_t c = p.address >> 20, r = p.address & 0x3ffff;
  if (rt->s.place) p.address = FNX_ADDRESS(c, FNX_SP_REG, rt->s.place(rt->s.x, p.fpga, c, r, k) & 0x3ffff);
  return p;
}

/* np register places in cycle k, with the value from `word` on */
int fnx_prepare(fnxrt *rt, struct list *l, const fnx_place *places, uint32_t np, size_t word, uint64_t k) {
  if (room(rt, l, np)) return FNXRT_EMEMORY;
  for (uint32_t q = 0; q < np; q++) {
    fnx_place p = physical(rt, places[q], k);
    l->x[l->n++] = (struct access){p.fpga, p.address, 2 * word + q};
  }
  return 0;
}

/* all the places where register r is written: master, copies, and those outside the registers that only the backend knows */
int fnx_prepare_register(fnxrt *rt, struct list *l, uint32_t r, size_t word, uint64_t k) {
  const struct chip_reg *x = &rt->reg[r];
  for (uint32_t c = 0; c < x->copies; c++)
    if (fnx_prepare(rt, l, rt->places + x->places + (size_t)c * x->np, x->np, word, k)) return FNXRT_EMEMORY;
  for (uint32_t q = 0; rt->s.outside && q < x->np; q++) {
    size_t n;
    while ((n = rt->s.outside(rt->s.x, r, q, k, rt->outside, rt->coutside)) > rt->coutside) {
      fnx_place *p = realloc(rt->outside, 2 * n * sizeof *p);
      if (!p) return fnx_no_memory(rt);
      rt->outside = p;
      rt->coutside = 2 * n;
    }
    if (room(rt, l, n)) return FNXRT_EMEMORY;
    for (size_t i = 0; i < n; i++) l->x[l->n++] = (struct access){rt->outside[i].fpga, rt->outside[i].address, 2 * word + q};
  }
  return 0;
}

static int by_place(const void *a, const void *b) {
  const struct access *x = a, *y = b;
  return x->f != y->f ? (x->f < y->f ? -1 : 1) : x->a < y->a ? -1 : x->a > y->a;
}
/* from l->x[i], how many elements fit in one group of words in a row; *n: how many words. The same place may be there more than once */
static size_t in_a_row(const struct list *l, size_t i, uint32_t *n) {
  size_t k = i + 1;
  *n = 1;
  for (; k < l->n && l->x[k].f == l->x[i].f && l->x[k].a - l->x[k - 1].a <= 1; k++) {
    if (l->x[k].a == l->x[k - 1].a) continue;
    if (*n == MAX_WORDS) break;
    ++*n;
  }
  return k - i;
}

static int read_port(fnxrt *rt, uint32_t f, uint32_t a, uint32_t *d, uint32_t n) {
  char text[FNX_TEXT + 1] = "";
  int e = rt->s.read(rt->s.x, f, a, d, n, text);
  return e ? fnx_backend_failed(rt, e, "reading from the machine", text) : 0;
}
static int write_port(fnxrt *rt, uint32_t f, uint32_t a, const uint32_t *d, uint32_t n) {
  char text[FNX_TEXT + 1] = "";
  int e = rt->s.write(rt->s.x, f, a, d, n, text);
  return e ? fnx_backend_failed(rt, e, "writing to the machine", text) : 0;
}

/* v starts from 0. Of a register only V is taken: bit 16 is the carry (ISA §6.1) */
int fnx_read_list(fnxrt *rt, struct list *l, uint32_t *v) {
  if (l->n) qsort(l->x, l->n, sizeof *l->x, by_place);
  for (size_t i = 0, k; i < l->n; i += k) {
    uint32_t n;
    int e;
    k = in_a_row(l, i, &n);
    if ((e = read_port(rt, l->x[i].f, l->x[i].a, rt->group, n))) return e;
    for (size_t z = i; z < i + k; z++) v[l->x[z].v / 2] |= (rt->group[l->x[z].a - l->x[i].a] & 0xffff) << 16 * (l->x[z].v % 2);
  }
  return 0;
}
/* with C = 0 (ISA §6.3). Where the same place is there more than once the value is the same (shared places of ISA §8) */
int fnx_write_list(fnxrt *rt, struct list *l, const uint32_t *v) {
  if (l->n) qsort(l->x, l->n, sizeof *l->x, by_place);
  for (size_t i = 0, k; i < l->n; i += k) {
    uint32_t n;
    int e;
    k = in_a_row(l, i, &n);
    for (size_t z = i; z < i + k; z++) rt->group[l->x[z].a - l->x[i].a] = v[l->x[z].v / 2] >> 16 * (l->x[z].v % 2) & 0xffff;
    if ((e = write_port(rt, l->x[i].f, l->x[i].a, rt->group, n))) return e;
  }
  return 0;
}

int fnx_check_width(fnxrt *rt, const uint32_t *v, uint32_t w, const char *name) {
  if (!too_wide(v, w)) return 0;
  return fnx_backend_failed(rt, FNXRT_EMACHINE, name, "the machine gives bits set above the width");
}

/* ---- memories ---- */
struct piece fnx_word(const struct memory *m, uint32_t entry, uint32_t k) {
  struct piece p;
  if (!m->pieces) return (struct piece){m->f, m->a + entry * m->wpe + k};
  p = m->pieces[entry / m->bank * m->wpe + k];
  p.a += entry % m->bank;
  return p;
}
/* a cut memory: one call for each piece touched, of at most a bank, that is at most W <= 32768 words. v is at 0 when reading */
static int cut_words(fnxrt *rt, const struct memory *m, uint32_t entry, uint32_t n, uint32_t *in, const uint32_t *out) {
  size_t p = words32(m->w), done = 0;
  int e = 0;
  while (n && !e) {
    uint32_t many = m->bank - entry % m->bank;
    if (many > n) many = n;
    for (uint32_t k = 0; k < m->wpe && !e; k++) {
      struct piece x = fnx_word(m, entry, k);
      if (out) {
        for (uint32_t z = 0; z < many; z++) rt->group[z] = out[(done + z) * p + k / 2] >> 16 * (k % 2) & 0xffff;
        e = write_port(rt, x.f, x.a, rt->group, many);
      } else if (!(e = read_port(rt, x.f, x.a, rt->group, many)))
        for (uint32_t z = 0; z < many; z++) in[(done + z) * p + k / 2] |= (rt->group[z] & 0xffff) << 16 * (k % 2);
    }
    entry += many; n -= many; done += many;
  }
  return e;
}
/* `n` entries from `entry`, words32(w) words each. A memory that is not cut sits in one core, so in a single call: W <= 32768 */
static int read_memory(fnxrt *rt, const struct memory *m, uint32_t entry, uint32_t n, uint32_t *v) {
  uint32_t p = words32(m->w);
  int e;
  if (!n) return 0;
  memset(v, 0, 4 * (size_t)n * p);
  if (m->pieces) {
    if ((e = cut_words(rt, m, entry, n, v, NULL))) return e;
    for (uint32_t z = 0; z < n && !e; z++, v += p) e = fnx_check_width(rt, v, m->w, m->name);
    return e;
  }
  if ((e = read_port(rt, m->f, m->a + entry * m->wpe, rt->group, n * m->wpe))) return e;
  for (uint32_t z = 0; z < n; z++, v += p) {
    for (uint32_t k = 0; k < m->wpe; k++) v[k / 2] |= (rt->group[z * m->wpe + k] & 0xffff) << 16 * (k % 2);
    if ((e = fnx_check_width(rt, v, m->w, m->name))) return e;
  }
  return 0;
}
static int write_memory(fnxrt *rt, const struct memory *m, uint32_t entry, uint32_t n, const uint32_t *v) {
  if (!n) return 0;
  if (m->pieces) return cut_words(rt, m, entry, n, NULL, v);
  for (uint32_t z = 0; z < n; z++, v += words32(m->w))
    for (uint32_t k = 0; k < m->wpe; k++) rt->group[z * m->wpe + k] = v[k / 2] >> 16 * (k % 2) & 0xffff;
  return write_port(rt, m->f, m->a + entry * m->wpe, rt->group, n * m->wpe);
}

int fnx_write_images(fnxrt *rt) {
  int e = 0;
  for (uint32_t i = 0; i < rt->nmem && !e; i++)
    if (rt->mem[i].image) e = write_memory(rt, &rt->mem[i], 0, rt->mem[i].entries, rt->mem[i].image);
  return e;
}

/* ---- by name ---- */
int fnxrt_read(fnxrt *rt, int h, uint32_t entry, uint32_t n, uint32_t *val) {
  const struct name *x;
  const struct chip_reg *r = NULL;
  const struct part *p = NULL;
  const struct output *u = NULL;
  struct list l = {0};
  uint32_t *v;
  int e = fnx_ready(rt, 0);
  if (e) return e;
  if (h < 0 || h >= fnxrt_count(rt) || rt->names[h].scope == FNXRT_INPUT || !val)
    return fnx_error(rt, FNXRT_EARGUMENT, "read: number %d is neither a register nor a memory nor an output", h);
  x = &rt->names[h];
  if (x->type == FNXRT_MEMORY) {
    const struct memory *m = &rt->mem[x->i];
    if (entry > m->entries || n > m->entries - entry) return fnx_error(rt, FNXRT_EARGUMENT, "%.300s: %u entries from %u, but it has %u", m->name, n, entry, m->entries);
    return read_memory(rt, m, entry, n, val);
  }
  if (entry || n != 1) return fnx_error(rt, FNXRT_EARGUMENT, "%.300s: it is not a memory, entry = 0 and n = 1 are needed", x->name);
  if (x->type == FNXRT_PORT_OUT) {
    u = &rt->outs[x->i];
    if (!rt->j) return fnx_error(rt, FNXRT_ESTATE, "%.300s: at cycle 0 an output has no value yet", x->name);
  } else {
    if (x->type == FNXRT_PART) p = &rt->parts[x->i];
    r = &rt->reg[p ? p->reg : x->i];
  }
  if (!(v = calloc(words32(u ? u->w : r->w), 4))) return fnx_no_memory(rt);
  e = fnx_prepare(rt, &l, rt->places + (u ? u->places : r->places), u ? u->np : r->np, 0, u ? rt->j - 1 : rt->j);
  if (!e && !(e = fnx_read_list(rt, &l, v)) && !(e = fnx_check_width(rt, v, u ? u->w : r->w, x->name)))
    fnx_extract(val, v, p ? p->bit : 0, p ? p->w : u ? u->w : r->w);
  free(v);
  free(l.x);
  return e;
}

/* the reads and writes of the recomputation of the derived registers, before touching the machine */
int fnx_prepare_derived(fnxrt *rt, struct list *read, struct list *write, uint64_t k) {
  int e = 0;
  for (size_t i = 0; i < rt->nused && !e; i++) {
    const struct chip_reg *r = &rt->reg[rt->used[i]];
    e = fnx_prepare(rt, read, rt->places + r->places, r->np, r->cache, k);
  }
  for (size_t i = 0; i < rt->nder && !e; i++) e = fnx_prepare_register(rt, write, rt->der[i].reg, rt->reg[rt->der[i].reg].cache, k);
  return e;
}

/* the register that a deposit touches, or NULL if it is a memory */
static const struct chip_reg *owner(const fnxrt *rt, const fnxrt_dep *d) {
  const struct name *x = &rt->names[d->h];
  return x->type == FNXRT_REGISTER ? &rt->reg[x->i] : x->type == FNXRT_PART ? &rt->reg[rt->parts[x->i].reg] : NULL;
}

static int check_deposit(fnxrt *rt, const fnxrt_dep *d, size_t i) {
  const struct name *x;
  const struct chip_reg *r;
  uint32_t w, entries = 1;
  if (d->h < 0 || d->h >= fnxrt_count(rt) || rt->names[d->h].scope != FNXRT_STATE)
    return fnx_error(rt, FNXRT_EARGUMENT, "deposit %zu: number %d is neither a register nor a memory", i, d->h);
  x = &rt->names[d->h];
  if ((r = owner(rt, d)) && r->derived) return fnx_error(rt, FNXRT_EARGUMENT, "%.300s: it is a derived register, it recomputes by itself", x->name);
  w = x->type == FNXRT_REGISTER ? r->w : x->type == FNXRT_PART ? rt->parts[x->i].w : rt->mem[x->i].w;
  if (!r && !rt->mem[x->i].loadable) return fnx_error(rt, FNXRT_EARGUMENT, "memory %.300s: the program does not say that its contents can be changed (`loadable`)", x->name);
  if (!r) entries = rt->mem[x->i].entries;
  if (d->entry > entries || d->n > entries - d->entry || (r && d->n != 1)) return fnx_error(rt, FNXRT_EARGUMENT, "%.300s: deposit of %u entries from %u, but it has %u", x->name, d->n, d->entry, entries);
  if (d->n && !d->val) return fnx_error(rt, FNXRT_EARGUMENT, "%.300s: deposit without values", x->name);
  for (uint32_t z = 0; z < d->n; z++)
    if (too_wide(d->val + (size_t)z * words32(w), w)) return fnx_error(rt, FNXRT_EARGUMENT, "%.300s: bits set above the width %u", x->name, w);
  return 0;
}

int fnxrt_deposit(fnxrt *rt, const fnxrt_dep *d, size_t n) {
  struct list before = {0}, write = {0}, dl = {0}, ds = {0};
  struct touch { uint32_t r; int reread; size_t off; } *t = NULL;
  size_t nt = 0, words = 0;
  uint32_t *v = NULL;
  int e = fnx_ready(rt, 0);
  if (e) return e;
  if (n && !d) return fnx_error(rt, FNXRT_EARGUMENT, "deposit: the list is missing");
  for (size_t i = 0; i < n; i++)
    if ((e = check_deposit(rt, &d[i], i))) return e;
  if (!n) return FNXRT_OK;
  /* the registers touched, once each; only those that start with a part are read back first */
  if (!(t = malloc(n * sizeof *t))) return fnx_no_memory(rt);
  for (size_t i = 0; i < n; i++) {
    const struct chip_reg *r = owner(rt, &d[i]);
    if (!r || rt->touched[r - rt->reg]) continue;
    t[nt] = (struct touch){(uint32_t)(r - rt->reg), rt->names[d[i].h].type == FNXRT_PART, words};
    rt->touched[r - rt->reg] = 1;
    words += words32(r->w);
    nt++;
  }
  for (size_t i = 0; i < nt && !e; i++) {
    const struct chip_reg *r = &rt->reg[t[i].r];
    if (t[i].reread) e = fnx_prepare(rt, &before, rt->places + r->places, r->np, t[i].off, rt->j);
    if (!e) e = fnx_prepare_register(rt, &write, t[i].r, t[i].off, rt->j);
  }
  if (!e && !(v = calloc(words + 1, 4))) e = fnx_no_memory(rt);
  if (!e) e = fnx_prepare_derived(rt, &dl, &ds, rt->j);
  /* from here on the machine is touched */
  if (!e) e = fnx_read_list(rt, &before, v);
  for (size_t i = 0; i < nt; i++) {
    const struct chip_reg *r = &rt->reg[t[i].r];
    if (!e && t[i].reread) e = fnx_check_width(rt, v + t[i].off, r->w, r->name);
    rt->touched[t[i].r] = (uint32_t)i;          /* from "touched" to "where it is in t" */
  }
  for (size_t i = 0; i < n && !e; i++) {        /* in the order of the group: each one sees those before it */
    const struct name *x = &rt->names[d[i].h];
    const struct chip_reg *r = owner(rt, &d[i]);
    if (!r) e = write_memory(rt, &rt->mem[x->i], d[i].entry, d[i].n, d[i].val);
    else {
      const struct part *p = x->type == FNXRT_PART ? &rt->parts[x->i] : NULL;
      fnx_insert(v + t[rt->touched[r - rt->reg]].off, d[i].val, p ? p->bit : 0, p ? p->w : r->w);
    }
  }
  for (size_t i = 0; i < nt; i++) rt->touched[t[i].r] = 0;
  if (!e) e = fnx_write_list(rt, &write, v);
  if (!e) e = fnx_recompute(rt, &dl, &ds);
  free(t); free(v); free(before.x); free(write.x); free(dl.x); free(ds.x);
  return e;
}

int fnxrt_image(fnxrt *rt, int h, uint32_t n, const uint32_t *val) {
  struct memory *m;
  uint32_t p;
  if (rt->inside || rt->cond == BROKEN) return fnx_ready(rt, 0);
  if (h < 0 || h >= fnxrt_count(rt) || rt->names[h].type != FNXRT_MEMORY) return fnx_error(rt, FNXRT_EARGUMENT, "image: number %d is not a memory", h);
  m = &rt->mem[rt->names[h].i];
  p = words32(m->w);
  if (!m->loadable || !m->image) return fnx_error(rt, FNXRT_EARGUMENT, "memory %.300s: the program does not say that its image can be changed (isa 104 or 105, `loadable`)", m->name);
  if (n > m->entries) return fnx_error(rt, FNXRT_EARGUMENT, "memory %.300s: image of %u entries, but it has %u", m->name, n, m->entries);
  if (n && !val) return fnx_error(rt, FNXRT_EARGUMENT, "memory %.300s: image without values", m->name);
  for (uint32_t z = 0; z < n; z++)
    if (too_wide(val + (size_t)z * p, m->w)) return fnx_error(rt, FNXRT_EARGUMENT, "memory %.300s: bits set above the width %u", m->name, m->w);
  memset(m->image, 0, 4 * (size_t)m->entries * p);
  if (n) memcpy(m->image, val, 4 * (size_t)n * p);
  rt->cond = MUST_LOAD;                         /* the machine still has the image of before: nobody can run with that one by mistake */
  return FNXRT_OK;
}

/* ---- snapshot ---- */
static fnxrt_snap *snap_new(const fnxrt *rt, size_t nqueue) {
  size_t m = rt->nstate + nqueue * rt->nwin;
  fnxrt_snap *f = m > (SIZE_MAX / 2 - sizeof *f) / 4 ? NULL : calloc(1, sizeof *f + 4 * m);
  if (!f) return NULL;
  memcpy(f->fingerprint, rt->fingerprint, 32);
  f->nstate = rt->nstate;
  f->nqueue = nqueue;
  f->ngroup = rt->nwin;
  return f;
}

int fnxrt_snapshot(fnxrt *rt, fnxrt_snap **out) {
  struct list l = {0};
  fnxrt_snap *f;
  int e = fnx_ready(rt, 0);
  if (e) return e;
  if (!out) return fnx_error(rt, FNXRT_EARGUMENT, "snapshot: where to put it is missing");
  *out = NULL;
  if (!(f = snap_new(rt, rt->queue.n))) return fnx_no_memory(rt);
  f->j = rt->j;
  f->error = rt->queue.error == FNXRT_EBENCH;   /* with memory exhausted the bench was not called: k is asked for again (§3 of the design) */
  if (rt->queue.n) memcpy(f->v + f->nstate, rt->queue.v + rt->queue.first * rt->nwin, 4 * rt->queue.n * rt->nwin);
  for (uint32_t i = 0; i < rt->nreg && !e; i++) e = fnx_prepare(rt, &l, rt->places + rt->reg[i].places, rt->reg[i].np, rt->reg[i].off, rt->j);
  for (uint32_t i = 0; rt->j && i < rt->nouts && !e; i++) e = fnx_prepare(rt, &l, rt->places + rt->outs[i].places, rt->outs[i].np, rt->outs[i].off, rt->j - 1);
  if (!e) e = fnx_read_list(rt, &l, f->v);
  for (uint32_t i = 0; i < rt->nreg && !e; i++) e = fnx_check_width(rt, f->v + rt->reg[i].off, rt->reg[i].w, rt->reg[i].name);
  for (uint32_t i = 0; i < rt->nouts && !e; i++) e = fnx_check_width(rt, f->v + rt->outs[i].off, rt->outs[i].w, rt->outs[i].name);
  for (uint32_t i = 0; i < rt->nmem && !e; i++) e = read_memory(rt, &rt->mem[i], 0, rt->mem[i].entries, f->v + rt->mem[i].off);
  free(l.x);
  if (e) free(f);
  else *out = f;
  return e;
}

/* ISA §6.4, in order: the cycle, the registers (derived ones included), the outputs of the previous cycle, the memories. The program is not
 * loaded again: nobody writes constants and instructions (ISA §2.5) */
int fnxrt_restore(fnxrt *rt, const fnxrt_snap *f) {
  char text[FNX_TEXT + 1] = "";
  struct list l = {0};
  uint32_t *queue = NULL;
  size_t nc;
  int e = fnx_ready(rt, 1);
  if (e) return e;
  if (!f) return fnx_error(rt, FNXRT_EARGUMENT, "restore: the snapshot is missing");
  if (memcmp(f->fingerprint, rt->fingerprint, 32)) return fnx_error(rt, FNXRT_EARGUMENT, "restore: the snapshot is of another program");
  nc = f->nqueue * f->ngroup;
  for (uint32_t i = 0; i < rt->nreg && !e; i++) e = fnx_prepare_register(rt, &l, i, rt->reg[i].off, f->j);
  for (uint32_t i = 0; f->j && i < rt->nouts && !e; i++) e = fnx_prepare(rt, &l, rt->places + rt->outs[i].places, rt->outs[i].np, rt->outs[i].off, f->j - 1);
  if (!e && !(queue = malloc(4 * nc + 4))) e = fnx_no_memory(rt);
  if (e) {
    free(l.x);
    return e;
  }
  if ((e = rt->s.write_cycle(rt->s.x, f->j, text))) e = fnx_backend_failed(rt, e, "writing the cycle number", text);
  if (!e) e = fnx_write_list(rt, &l, f->v);
  for (uint32_t i = 0; i < rt->nmem && !e; i++) e = write_memory(rt, &rt->mem[i], 0, rt->mem[i].entries, f->v + rt->mem[i].off);
  free(l.x);
  if (e) {
    free(queue);
    return e;
  }
  memcpy(queue, f->v + f->nstate, 4 * nc);
  free(rt->queue.v);
  rt->queue = (struct queue){queue, 0, f->nqueue, f->nqueue, f->error ? FNXRT_EBENCH : 0, "the error was in the snapshot"};
  rt->j = f->j;
  for (uint32_t i = 0; i < rt->nins; i++) rt->ins[i].given = 0;
  rt->cond = GOOD;
  return FNXRT_OK;
}

uint64_t fnxrt_snap_cycle(const fnxrt_snap *f) { return f->j; }
void fnxrt_snap_free(fnxrt_snap *f) { free(f); }

/* The file, lowest byte first: "FNXFOTO1", fingerprint (32), cycle (8), queued groups (8), queued error (4), words of state and
 * groups (4 each), sha256 of everything that comes before it. */
#define HEADER 60
static void put(uint8_t *p, uint64_t v, int n) {
  for (int i = 0; i < n; i++) p[i] = (uint8_t)(v >> 8 * i);
}
static uint64_t get(const uint8_t *p, int n) {
  uint64_t v = 0;
  while (n--) v = v << 8 | p[n];
  return v;
}

static int write_snap(FILE *o, const fnxrt_snap *f) {
  struct sha256 h;
  uint8_t t[4096], end[32];
  size_t m = f->nstate + f->nqueue * f->ngroup, k = HEADER;
  memcpy(t, "FNXFOTO1", 8);
  memcpy(t + 8, f->fingerprint, 32);
  put(t + 40, f->j, 8);
  put(t + 48, f->nqueue, 8);
  put(t + 56, (uint64_t)f->error, 4);
  fnx_sha256_start(&h);
  for (size_t i = 0; i <= m; i++) {
    if (i == m || k + 4 > sizeof t) {
      fnx_sha256_add(&h, t, k);
      if (fwrite(t, 1, k, o) != k) return 0;
      k = 0;
    }
    if (i < m) put(t + k, f->v[i], 4);
    k += 4;
  }
  fnx_sha256_finish(&h, end);
  return fwrite(end, 1, 32, o) == 32;
}

int fnxrt_snap_save(fnxrt *rt, const fnxrt_snap *f, const char *file) {
  char *name;
  FILE *o;
  int ok;
  if (rt->inside) return fnx_ready(rt, 0);
  if (!f || !file) return fnx_error(rt, FNXRT_EARGUMENT, "snapshot to file: the snapshot or the name is missing");
  if (!(name = malloc(strlen(file) + 5))) return fnx_no_memory(rt);
  strcat(strcpy(name, file), ".tmp");           /* and then it is renamed: a good snapshot is not ruined halfway */
  if ((ok = (o = fopen(name, "wb")) != NULL)) {
    ok = write_snap(o, f);
    ok = !fclose(o) && ok && !rename(name, file);
    if (!ok) remove(name);
  }
  free(name);
  return ok ? FNXRT_OK : fnx_error(rt, FNXRT_EFILE, "%.400s: cannot be written", file);
}

/* does every value fit in its width? The sha256 does not say so, if another program wrote the file */
static int snap_sane(const fnxrt *rt, const fnxrt_snap *f) {
  for (uint32_t i = 0; i < rt->nreg; i++)
    if (too_wide(f->v + rt->reg[i].off, rt->reg[i].w)) return 0;
  for (uint32_t i = 0; i < rt->nouts; i++)
    if (too_wide(f->v + rt->outs[i].off, rt->outs[i].w)) return 0;
  for (uint32_t i = 0; i < rt->nmem; i++)
    for (uint32_t z = 0; z < rt->mem[i].entries; z++)
      if (too_wide(f->v + rt->mem[i].off + (size_t)z * words32(rt->mem[i].w), rt->mem[i].w)) return 0;
  for (size_t g = 0; rt->nwin && g < f->nqueue; g++)      /* without words the number comes from the file: nothing limits it */
    for (uint32_t i = 0; i < rt->nins; i++)
      if (too_wide(f->v + f->nstate + g * f->ngroup + rt->ins[i].bench, rt->ins[i].w)) return 0;
  return 1;
}

int fnxrt_snap_read(fnxrt *rt, const char *file, fnxrt_snap **out) {
  struct sha256 h;
  uint8_t t[4096], end[32], *p;
  FILE *i = NULL;
  long length = 0;
  uint64_t nc = 0;
  size_t m = 0;
  fnxrt_snap *f = NULL;
  int e = 0;
  if (rt->inside || rt->cond == BROKEN) return fnx_ready(rt, 0);
  if (!out || !file) return fnx_error(rt, FNXRT_EARGUMENT, "snapshot from file: the name or where to put it is missing");
  *out = NULL;
  if (!(i = fopen(file, "rb")) || fseek(i, 0, SEEK_END) || (length = ftell(i)) < 0 || fseek(i, 0, SEEK_SET))
    e = fnx_error(rt, FNXRT_EFILE, "%.400s: cannot be read", file);
  else if (length < HEADER + 32 || fread(t, 1, HEADER, i) != HEADER || memcmp(t, "FNXFOTO1", 8))
    e = fnx_error(rt, FNXRT_EFILE, "%.400s: it is not a snapshot", file);
  else if (memcmp(t + 8, rt->fingerprint, 32)) e = fnx_error(rt, FNXRT_EFILE, "%.400s: the snapshot is of another program", file);
  else {
    size_t words = ((size_t)length - HEADER - 32) / 4;
    nc = get(t + 48, 8);
    /* the groups of a program without inputs have no words: there only the sha256 vouches for the number */
    if (((size_t)length - HEADER) % 4 || words < rt->nstate || (rt->nwin ? nc != (words - rt->nstate) / rt->nwin || (words - rt->nstate) % rt->nwin : words != rt->nstate))
      e = fnx_error(rt, FNXRT_EFILE, "%.400s: wrong length", file);
    else if (!(f = snap_new(rt, (size_t)nc))) e = fnx_no_memory(rt);
  }
  if (!e) {
    f->j = get(t + 40, 8);
    f->error = get(t + 56, 4) != 0;
    m = f->nstate + f->nqueue * f->ngroup;
    p = (uint8_t *)f->v;                        /* read in place, then swapped if needed */
    fnx_sha256_start(&h);
    fnx_sha256_add(&h, t, HEADER);
    if (fread(p, 1, 4 * m, i) != 4 * m || fread(t, 1, 32, i) != 32) e = fnx_error(rt, FNXRT_EFILE, "%.400s: cannot be read to the end", file);
    else {
      fnx_sha256_add(&h, p, 4 * m);
      fnx_sha256_finish(&h, end);
      if (memcmp(t, end, 32)) e = fnx_error(rt, FNXRT_EFILE, "%.400s: corrupt snapshot", file);
      for (size_t k = 0; k < m; k++) f->v[k] = (uint32_t)get(p + 4 * k, 4);
      if (!e && !snap_sane(rt, f)) e = fnx_error(rt, FNXRT_EFILE, "%.400s: it has bits set above a width", file);
    }
  }
  if (i) fclose(i);
  if (e) free(f);
  else *out = f;
  return e;
}
