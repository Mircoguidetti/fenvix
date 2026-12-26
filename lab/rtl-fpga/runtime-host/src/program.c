/* The two files of the program (ISA v4 §8), the map of the names and its checks. What is in the tables of the core (instructions,
 * mailboxes, batches, constants) is checked by the backend: here one only looks at whether names and places fit together. */
#include "internal.h"
#include "sha256.h"
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_WIDTH (1u << 24)
#define LANE_SLOTS 8u
#define LANE_REGISTERS 4096u
#define MAX_NODE_WIDTH (1u << 16)       /* in the cones: a division costs the square of the width, here a quarter of a second */

int fnx_error(fnxrt *rt, int code, const char *f, ...) {
  va_list a;
  va_start(a, f);
  vsnprintf(rt->text, sizeof rt->text, f, a);
  va_end(a);
  return rt->code = code;
}
int fnx_no_memory(fnxrt *rt) { return fnx_error(rt, FNXRT_EMEMORY, "host memory exhausted"); }

int fnx_ready(fnxrt *rt, int or_must_restore) {
  if (rt->inside) return fnx_error(rt, FNXRT_ESTATE, "called from inside a run: the bench can only use the names");
  if (rt->cond == GOOD || (or_must_restore && rt->cond == MUST_RESTORE)) return 0;
  return fnx_error(rt, FNXRT_ESTATE, rt->cond == MUST_RESTORE ? "after a bench error fnxrt_load or fnxrt_restore is needed"
                                      : rt->cond == MUST_LOAD ? "fnxrt_load is needed first" : "the program was not opened");
}

int fnx_backend_failed(fnxrt *rt, int code, const char *where, const char *text) {
  if (rt->cond != BROKEN) rt->cond = MUST_LOAD;
  if (!(rt->cond == BROKEN && code == FNXRT_EPROGRAM) && code != FNXRT_EUNSUITABLE && code != FNXRT_ETIMEOUT && code != FNXRT_EMACHINE &&
      code != FNXRT_EMEMORY) code = FNXRT_EBACKEND;
  return fnx_error(rt, code, "%s: %s", where, text[0] ? text : "error without a text");
}

/* ---- reading the document ---- */
/* the functions below return 0, or -1 with the error already written */
#define D (&rt->doc)
#define X(i) (D->x[i])
#define KEY(i) (D->t + X(i).key)
#define INVALID(...) (fnx_error(rt, FNXRT_EPROGRAM, __VA_ARGS__), -1)

static int integer(fnxrt *rt, uint32_t i, const char *what, int64_t min, int64_t max, uint32_t *v) {
  if (!i) return INVALID("%s: missing", what);
  if (X(i).type != J_INTEGER) return INVALID("%s: an integer is needed", what);
  if (X(i).v.i < min || X(i).v.i > max) return INVALID("%s: %lld outside %lld-%lld", what, (long long)X(i).v.i, (long long)min, (long long)max);
  *v = (uint32_t)X(i).v.i;
  return 0;
}
static int field(fnxrt *rt, uint32_t o, const char *name, const char *k, int64_t min, int64_t max, uint32_t *v) {
  char what[400];
  snprintf(what, sizeof what, "%.300s, %s", name, k);
  return integer(rt, fnx_json_find(D, o, k), what, min, max, v);
}
static int find_typed(fnxrt *rt, uint32_t o, const char *name, const char *k, int type, uint32_t *i) {
  *i = fnx_json_find(D, o, k);
  if (!*i || X(*i).type != type) return INVALID("%.300s: %s %s", name, k, *i ? "has the wrong shape" : "is missing");
  return 0;
}
static int text(fnxrt *rt, uint32_t i, const char *what, const char **s) {
  if (!i || X(i).type != J_TEXT) return INVALID("%.300s: a name is needed", what);
  *s = D->t + X(i).v.text;
  return 0;
}

/* ---- names ---- */
static size_t hash_name(int scope, const char *s) {
  uint64_t h = 1469598103934665603u + (uint64_t)scope;
  for (; *s; s++) h = (h ^ (unsigned char)*s) * 1099511628211u;
  return (size_t)(h ^ h >> 29);
}
static int lookup(const fnxrt *rt, int scope, const char *s) {
  if (!rt->mtab) return -1;
  for (size_t h = hash_name(scope, s) & (rt->mtab - 1); rt->tab[h]; h = (h + 1) & (rt->mtab - 1)) {
    const struct name *x = &rt->names[rt->tab[h] - 1];
    if (x->scope == scope && !strcmp(x->name, s)) return (int)rt->tab[h] - 1;
  }
  return -1;
}
static int add_name(fnxrt *rt, int scope, int type, const char *s, uint32_t i) {
  size_t h;
  if (lookup(rt, scope, s) >= 0) return INVALID("two equal names: %.300s", s);
  rt->names[rt->nnames] = (struct name){s, scope, type, i};
  for (h = hash_name(scope, s) & (rt->mtab - 1); rt->tab[h];) h = (h + 1) & (rt->mtab - 1);
  rt->tab[h] = ++rt->nnames;
  return 0;
}

/* ---- places ---- */
/* places already taken by the state: open-addressing set. The key is never 0 */
struct set { uint64_t *x; size_t m; };
static uint64_t key(fnx_place p) { return ((uint64_t)p.fpga << 32 | p.address) + 1; }
static int inside(struct set *s, fnx_place p, int put) {
  uint64_t k = key(p);
  size_t h = (size_t)(k * 0x9e3779b97f4a7c15u >> 20) & (s->m - 1);
  for (; s->x[h]; h = (h + 1) & (s->m - 1))
    if (s->x[h] == k) return 1;
  if (put) s->x[h] = k;
  return 0;
}

struct map {                    /* what is needed only while opening */
  uint32_t F, core, R, W;
  uint8_t *present;             /* present[f * core + c]: the core exists */
  uint8_t *lane;                /* lane[f]: FPGA f has a lane, which is core number `core`. NULL if the program is not isa 5 */
  struct set state;
};

/* [FPGA, core, register] */
static int read_place(fnxrt *rt, const struct map *m, uint32_t i, const char *name, fnx_place *p) {
  uint32_t v[3], k = fnx_json_child(D, i);
  int here = 0;                 /* 1: in the lane */
  if (X(i).type != J_LIST || X(i).n != 3) return INVALID("%.300s: a place is [FPGA, core, register]", name);
  for (int z = 0; z < 3; z++, k = X(k).next) {
    if (integer(rt, k, name, 0, (int64_t)(z == 0 ? m->F : z == 1 ? m->core + !!m->lane : here ? LANE_REGISTERS : m->R) - 1, &v[z])) return -1;
    here = z && v[1] == m->core;
  }
  if (here ? !m->lane[v[0]] : !m->present[v[0] * m->core + v[1]]) return INVALID("%.300s: core %u of FPGA %u does not exist", name, v[1], v[0]);
  *p = (fnx_place){v[0], FNX_ADDRESS(v[1], FNX_SP_REG, v[2])};
  return 0;
}
/* np places into rt->places */
static int read_places(fnxrt *rt, const struct map *m, uint32_t i, const char *name, uint32_t np) {
  uint32_t k = fnx_json_child(D, i);
  if (X(i).type != J_LIST || X(i).n != np) return INVALID("%.300s: %u places are needed", name, np);
  for (; k; k = X(k).next)
    if (read_place(rt, m, k, name, &rt->places[rt->nplaces++])) return -1;
  return 0;
}

static int registers(fnxrt *rt, struct map *m, uint32_t o) {
  for (uint32_t k = fnx_json_child(D, o); k; k = X(k).next) {
    struct chip_reg *r = &rt->reg[rt->nreg];
    uint32_t master, cop, c;
    r->name = KEY(k);
    r->cache = SIZE_MAX;
    r->places = rt->nplaces;
    r->off = rt->nstate;
    if (field(rt, k, r->name, "w", 1, MAX_WIDTH, &r->w) || find_typed(rt, k, r->name, "padrone", J_LIST, &master) ||
        find_typed(rt, k, r->name, "copie", J_LIST, &cop)) return -1;
    r->np = words16(r->w);
    r->copies = 1 + X(cop).n;
    if (read_places(rt, m, master, r->name, r->np)) return -1;
    for (c = fnx_json_child(D, cop); c; c = X(c).next)
      if (read_places(rt, m, c, r->name, r->np)) return -1;
    for (size_t i = 0; i < (size_t)r->copies * r->np; i++) {
      const fnx_place *p = &rt->places[r->places + i], *q = &rt->places[r->places + i % r->np];
      if (i >= r->np && p->fpga == q->fpga && p->address == q->address) continue;       /* the copy uses the master's word (§8) */
      if (inside(&m->state, *p, 1))
        return INVALID("%.300s: place [%u, %u, %u] is already taken by a register", r->name, p->fpga, p->address >> 20, p->address & 0x3ffff);
    }
    if (add_name(rt, FNXRT_STATE, FNXRT_REGISTER, r->name, rt->nreg)) return -1;
    rt->nstate += words32(r->w);
    rt->nreg++;
  }
  return 0;
}

static int by_register_and_bit(const void *a, const void *b) {
  const struct part *x = a, *y = b;
  return x->reg != y->reg ? (x->reg < y->reg ? -1 : 1) : x->bit < y->bit ? -1 : x->bit > y->bit;
}
static int parts(fnxrt *rt, uint32_t o) {
  if (!o) return 0;
  for (uint32_t k = fnx_json_child(D, o); k; k = X(k).next) {
    struct part *p = &rt->parts[rt->nparts++];
    const char *s;
    int h;
    p->name = KEY(k);
    if (text(rt, fnx_json_find(D, k, "registro"), p->name, &s)) return -1;
    if ((h = lookup(rt, FNXRT_STATE, s)) < 0) return INVALID("%.300s: lives in %.300s, which is not a register", p->name, s);
    p->reg = rt->names[h].i;
    if (field(rt, k, p->name, "bit", 0, (int64_t)rt->reg[p->reg].w - 1, &p->bit) ||
        field(rt, k, p->name, "w", 1, (int64_t)rt->reg[p->reg].w - p->bit, &p->w)) return -1;
  }
  if (rt->nparts) qsort(rt->parts, rt->nparts, sizeof *rt->parts, by_register_and_bit);
  for (uint32_t i = 1; i < rt->nparts; i++) {
    const struct part *p = &rt->parts[i], *q = p - 1;
    if (q->reg == p->reg && q->bit + q->w > p->bit) return INVALID("%.300s and %.300s overlap", q->name, p->name);
  }
  for (uint32_t i = 0; i < rt->nparts; i++)     /* afterwards: while they are being read, the state names are only registers */
    if (add_name(rt, FNXRT_STATE, FNXRT_PART, rt->parts[i].name, i)) return -1;
  return 0;
}

static int outputs(fnxrt *rt, struct map *m, uint32_t o) {
  for (uint32_t k = fnx_json_child(D, o); k; k = X(k).next) {
    struct output *u = &rt->outs[rt->nouts];
    uint32_t p;
    u->name = KEY(k);
    u->places = rt->nplaces;
    u->off = rt->nstate;
    if (field(rt, k, u->name, "w", 1, MAX_WIDTH, &u->w) || find_typed(rt, k, u->name, "parole", J_LIST, &p)) return -1;
    u->np = words16(u->w);
    if (read_places(rt, m, p, u->name, u->np)) return -1;
    for (uint32_t i = 0; i < u->np; i++)
      if (inside(&m->state, rt->places[u->places + i], 0)) return INVALID("output %.300s: one of its places belongs to a register", u->name);
    if (add_name(rt, FNXRT_OUTPUT, FNXRT_PORT_OUT, u->name, rt->nouts)) return -1;
    rt->nstate += words32(u->w);
    rt->nouts++;
  }
  return 0;
}

static int inputs(fnxrt *rt, uint32_t o) {
  for (uint32_t k = fnx_json_child(D, o); k; k = X(k).next) {
    struct input *x = &rt->ins[rt->nins];
    x->name = KEY(k);
    x->bench = rt->nwin;
    if (field(rt, k, x->name, "w", 1, MAX_WIDTH, &x->w) || add_name(rt, FNXRT_INPUT, FNXRT_PORT_IN, x->name, rt->nins)) return -1;
    rt->nwin += words32(x->w);
    rt->nins++;
  }
  return 0;
}

static uint32_t pieces_of(const struct memory *x) { return ((x->entries - 1) / x->bank + 1) * x->wpe; }
static uint32_t piece_entries(const struct memory *x, uint32_t k) {      /* the last bank has those that are left */
  uint32_t left = x->entries - k / x->wpe * x->bank;
  return left < x->bank ? left : x->bank;
}
struct span { uint32_t f, a, n; const char *name; };             /* a stretch of the memory of a core, and of whom it is */
static int by_place(const void *a, const void *b) {
  const struct span *x = a, *y = b;
  uint64_t p = (uint64_t)x->f << 32 | x->a, q = (uint64_t)y->f << 32 | y->a;
  return p < q ? -1 : p > q;
}
/* a memory cut in pieces, bank by bank and in each bank from the lowest word of an entry */
static int cut_memory(fnxrt *rt, const struct map *m, uint32_t k, uint32_t list, struct memory *x) {
  uint32_t n = 0, core, base;
  if (X(list).type != J_LIST) return INVALID("memory %.300s: pezzi: a list is needed", x->name);
  if (fnx_json_find(D, k, "fpga") || fnx_json_find(D, k, "core") || fnx_json_find(D, k, "base"))
    return INVALID("memory %.300s: cut in pieces, and with a place of its own", x->name);
  if (field(rt, k, x->name, "w", 1, MAX_WIDTH, &x->w) || field(rt, k, x->name, "parole_per_voce", 1, words16(MAX_WIDTH), &x->wpe) ||
      field(rt, k, x->name, "profondita", 1, INT32_MAX, &x->entries) || field(rt, k, x->name, "banco", 1, 32768, &x->bank)) return -1;
  if (x->wpe != words16(x->w)) return INVALID("memory %.300s: %u words per entry, but %u bits want %u", x->name, x->wpe, x->w, words16(x->w));
  if (x->bank & (x->bank - 1)) return INVALID("memory %.300s: a bank of %u entries is not a power of 2", x->name, x->bank);
  if (X(list).n < 2 || X(list).n != (uint64_t)((x->entries - 1) / x->bank + 1) * x->wpe) return INVALID("memory %.300s: %u pieces are not those of its size", x->name, X(list).n);
  if (!(x->pieces = calloc(X(list).n, sizeof *x->pieces))) return fnx_no_memory(rt), -1;
  for (uint32_t i = fnx_json_child(D, list); i; i = X(i).next, n++) {
    if (X(i).type != J_OBJECT) return INVALID("memory %.300s: a piece has fpga, core, base", x->name);
    if (field(rt, i, x->name, "fpga", 0, (int64_t)m->F - 1, &x->pieces[n].f) || field(rt, i, x->name, "core", 0, (int64_t)m->core - 1, &core) ||
        field(rt, i, x->name, "base", 0, (int64_t)m->W - 1, &base)) return -1;
    if (!m->present[x->pieces[n].f * m->core + core]) return INVALID("memory %.300s: core %u of FPGA %u does not exist", x->name, core, x->pieces[n].f);
    if (base + piece_entries(x, n) > m->W) return INVALID("memory %.300s: goes past the end of the memory of the core", x->name);
    x->pieces[n].a = FNX_ADDRESS(core, FNX_SP_MEM, base);
  }
  return 0;
}
static int overlap(fnxrt *rt) {
  struct span *s;
  size_t n = 0, z = 0;
  int e = 0;
  for (uint32_t i = 0; i < rt->nmem; i++) n += rt->mem[i].pieces ? pieces_of(&rt->mem[i]) : 1;
  if (n < 2) return 0;
  if (!(s = malloc(n * sizeof *s))) return fnx_no_memory(rt), -1;
  for (uint32_t i = 0; i < rt->nmem; i++) {
    const struct memory *x = &rt->mem[i];
    if (!x->pieces) s[z++] = (struct span){x->f, x->a, x->wpe * x->entries, x->name};
    else for (uint32_t k = 0; k < pieces_of(x); k++) s[z++] = (struct span){x->pieces[k].f, x->pieces[k].a, piece_entries(x, k), x->name};
  }
  qsort(s, z, sizeof *s, by_place);
  for (size_t i = 1; i < z && !e; i++)
    if (s[i - 1].f == s[i].f && s[i - 1].a + s[i - 1].n > s[i].a) e = INVALID("memories %.300s and %.300s overlap", s[i - 1].name, s[i].name);
  free(s);
  return e;
}
static int memories(fnxrt *rt, const struct map *m, uint32_t o) {
  for (uint32_t k = fnx_json_child(D, o); k; k = X(k).next) {
    struct memory *x = &rt->mem[rt->nmem];
    uint32_t core, base, pieces = fnx_json_find(D, k, "pezzi");
    x->name = KEY(k);
    x->off = rt->nstate;
    if (pieces) {
      rt->nmem++;                                                /* counted at once: its pieces are given back when the program is closed */
      if (cut_memory(rt, m, k, pieces, x) || add_name(rt, FNXRT_STATE, FNXRT_MEMORY, x->name, rt->nmem - 1)) return -1;
      rt->nstate += (size_t)words32(x->w) * x->entries;
      continue;
    }
    if (field(rt, k, x->name, "fpga", 0, (int64_t)m->F - 1, &x->f) || field(rt, k, x->name, "core", 0, (int64_t)m->core - 1, &core) ||
        field(rt, k, x->name, "base", 0, (int64_t)m->W - 1, &base) || field(rt, k, x->name, "w", 1, 16 * (int64_t)m->W, &x->w) ||
        field(rt, k, x->name, "parole_per_voce", 1, m->W, &x->wpe) || field(rt, k, x->name, "profondita", 1, m->W, &x->entries)) return -1;
    if (!m->present[x->f * m->core + core]) return INVALID("memory %.300s: core %u of FPGA %u does not exist", x->name, core, x->f);
    if (x->wpe != words16(x->w)) return INVALID("memory %.300s: %u words per entry, but %u bits want %u", x->name, x->wpe, x->w, words16(x->w));
    if ((uint64_t)base + (uint64_t)x->wpe * x->entries > m->W) return INVALID("memory %.300s: goes past the end of the memory of the core", x->name);
    x->a = FNX_ADDRESS(core, FNX_SP_MEM, base);
    if (add_name(rt, FNXRT_STATE, FNXRT_MEMORY, x->name, rt->nmem)) return -1;
    rt->nstate += (size_t)words32(x->w) * x->entries;
    rt->nmem++;
  }
  return overlap(rt);
}

/* ---- first contents of the memories (ISA §8) ---- */
/* a number in hexadecimal, without zeros in front, into words that are at 0 */
static int hex_word(fnxrt *rt, const struct memory *m, const char *s, uint32_t *v) {
  size_t n = strlen(s);
  uint32_t bits = 0;
  int bad = !n || *s == '0';
  for (size_t i = 0; i < n; i++) bad |= !((s[i] >= '0' && s[i] <= '9') || (s[i] >= 'a' && s[i] <= 'f'));
  if (bad) return INVALID("image of %.300s: \"%.40s\" is not a hexadecimal number from 1 up", m->name, s);
  for (uint32_t x = (uint32_t)(*s <= '9' ? *s - '0' : *s - 'a' + 10); x; x >>= 1) bits++;
  if (n > MAX_WIDTH / 4 + 1 || 4 * (n - 1) + bits > m->w) return INVALID("image of %.300s: \"%.40s\" is wider than %u bits", m->name, s, m->w);
  for (size_t i = 0; i < n; i++) {
    char c = s[n - 1 - i];
    v[i / 8] |= (uint32_t)(c <= '9' ? c - '0' : c - 'a' + 10) << 4 * (i % 8);
  }
  return 0;
}
static int one_image(fnxrt *rt, uint32_t o) {
  const char *name = KEY(o), *s;
  uint32_t words, i, path, next = 0;
  struct memory *m;
  int h = lookup(rt, FNXRT_STATE, name);
  if (h < 0 || rt->names[h].type != FNXRT_MEMORY) return INVALID("image of %.300s: it is not a memory", name);
  m = &rt->mem[rt->names[h].i];
  if (find_typed(rt, o, name, "words", J_LIST, &words)) return -1;
  if ((path = fnx_json_find(D, o, "path")) && X(path).type != J_NULL && text(rt, path, "image, path", &m->path)) return -1;
  if (!(m->image = calloc((size_t)m->entries * words32(m->w), 4))) return fnx_no_memory(rt), -1;
  for (uint32_t k = fnx_json_child(D, words); k; k = X(k).next, next = i + 1) {
    uint32_t a = fnx_json_child(D, k);
    if (X(k).type != J_LIST || X(k).n != 2) return INVALID("image of %.300s: a word is [index, value]", name);
    if (integer(rt, a, "image, index of a word", next, (int64_t)m->entries - 1, &i) || text(rt, X(a).next, name, &s) ||
        hex_word(rt, m, s, m->image + (size_t)i * words32(m->w))) return -1;
  }
  return 0;
}
/* `loadable` and `immagini`. Before isa 104 there are no images, and a missing `loadable` says that no memory may be written from outside */
static int images(fnxrt *rt) {
  uint32_t o = fnx_json_find(D, 0, "immagini"), l = fnx_json_find(D, 0, "loadable"), der;
  const char *s;
  int h;
  if (!rt->with_images && o) return INVALID("immagini: only with isa 104");
  if (rt->with_images && (find_typed(rt, 0, "program", "immagini", J_OBJECT, &o) || find_typed(rt, 0, "program", "loadable", J_LIST, &l) ||
                          find_typed(rt, 0, "program", "derivati", J_LIST, &der))) return -1;
  if (rt->with_images && !X(o).n) return INVALID("immagini: isa 104 without images");
  if (l && X(l).type != J_LIST) return INVALID("loadable: a list is needed");
  for (uint32_t k = l ? fnx_json_child(D, l) : 0; k; k = X(k).next) {
    if (text(rt, k, "loadable", &s)) return -1;
    if ((h = lookup(rt, FNXRT_STATE, s)) < 0 || rt->names[h].type != FNXRT_MEMORY) return INVALID("loadable: %.300s is not a memory", s);
    if (rt->mem[rt->names[h].i].loadable) return INVALID("loadable: %.300s appears twice", s);
    rt->mem[rt->names[h].i].loadable = 1;
  }
  for (uint32_t k = rt->with_images ? fnx_json_child(D, o) : 0; k; k = X(k).next)
    if (one_image(rt, k)) return -1;
  return 0;
}

/* whether `a` starts from a file, the same as `b` */
static int same_file(const struct memory *a, const struct memory *b) { return a->path && b->path && !strcmp(a->path, b->path); }

/* the warnings of the backend, then one line for each memory that starts from the same file as one before it, if one of those of that file can be changed */
static char *all_warnings(const fnxrt *rt, const char *s) {
  char *out = NULL;
  size_t n = 0;
  for (int pass = 0; pass < 2; pass++) {
    if (pass && !(out = malloc(n + 1))) return NULL;
    n = strlen(s);
    if (pass) memcpy(out, s, n + 1);
    for (uint32_t i = 1; i < rt->nmem; i++)
      for (uint32_t j = i; j-- > 0;) {
        const struct memory *a = &rt->mem[j], *b = &rt->mem[i];
        if (!same_file(a, b)) continue;
        uint32_t c = 0;
        while (c < rt->nmem && !(rt->mem[c].loadable && same_file(&rt->mem[c], b))) c++;
        if (c == rt->nmem) break;
        const char *line[] = {n ? "\n" : "", "memories ", a->name, " and ", b->name, " start from the same file: fnxrt_image changes only the memory that it names"};
        for (size_t k = 0; k < sizeof line / sizeof *line; k++) {
          if (pass) strcpy(out + n, line[k]);
          n += strlen(line[k]);
        }
        break;
      }
  }
  return out;
}

static int conditions(fnxrt *rt, uint32_t o) {
  if (!o) return 0;
  if (X(o).type != J_LIST || X(o).n > 16) return INVALID("condizioni: a list of at most 16 names is needed");
  for (uint32_t k = fnx_json_child(D, o); k; k = X(k).next) {
    if (text(rt, k, "condizioni", &rt->cnd[rt->ncnd])) return -1;
    for (int i = 0; i < rt->ncnd; i++)
      if (!strcmp(rt->cnd[i], rt->cnd[rt->ncnd])) return INVALID("condition %.300s repeated", rt->cnd[i]);
    rt->ncnd++;
  }
  return 0;
}

/* ---- derived registers ---- */
struct cones { size_t nnodes, nargs, nfetch, nconst, cconst, off; uint32_t w; };   /* how much is already used; w: the widest node */

/* makes room for n more words, set to 0, at the end of rt->constants: users keep the place, not the pointer */
static int constants_room(fnxrt *rt, struct cones *c, size_t n) {
  if (c->nconst + n > c->cconst) {
    size_t cap = 2 * (c->nconst + n);
    uint32_t *v = realloc(rt->constants, 4 * cap);
    if (!v) return fnx_no_memory(rt), -1;
    rt->constants = v;
    c->cconst = cap;
  }
  memset(rt->constants + c->nconst, 0, 4 * n);
  return 0;
}
/* an integer >= 0 of any length; g->w is its number of bits, at least 1 */
static int constant(fnxrt *rt, struct cones *c, uint32_t i, const char *name, struct arg *g) {
  uint32_t *v, n = 1;
  if (!i || (X(i).type != J_INTEGER && X(i).type != J_BIG)) return INVALID("derived %.300s: an integer is needed", name);
  if (X(i).type == J_INTEGER ? X(i).v.i < 0 : D->t[X(i).v.text] == '-') return INVALID("derived %.300s: negative constant", name);
  if (constants_room(rt, c, X(i).type == J_INTEGER ? 2 : X(i).n / 9 + 2)) return -1;
  v = rt->constants + c->nconst;
  if (X(i).type == J_INTEGER) {
    v[0] = (uint32_t)X(i).v.i;
    if ((v[1] = (uint32_t)(X(i).v.i >> 32))) n = 2;
  } else {
    const char *t = D->t + X(i).v.text, *end = t + X(i).n;
    while (t < end) {                           /* nine digits at a time */
      uint32_t ten = 1;
      uint64_t r = 0;
      for (int k = 0; k < 9 && t < end; k++, ten *= 10) r = 10 * r + (uint64_t)(*t++ - '0');
      for (uint32_t q = 0; q < n; q++) {
        r += (uint64_t)v[q] * ten;
        v[q] = (uint32_t)r;
        r >>= 32;
      }
      if (r) v[n++] = (uint32_t)r;
    }
  }
  *g = (struct arg){1, c->nconst, 32 * n};
  while (g->w > 1 && !(v[(g->w - 1) / 32] >> (g->w - 1) % 32 & 1)) g->w--;
  c->nconst += n;
  return 0;
}
/* constant g, w bits wide: a copy with the zeros above */
static int widen(fnxrt *rt, struct cones *c, struct arg *g, uint32_t w, const char *name) {
  if (g->w > w) return INVALID("derived %.300s: a constant of %u bits where %u are needed", name, g->w, w);
  if (constants_room(rt, c, words32(w))) return -1;
  memcpy(rt->constants + c->nconst, rt->constants + g->off, 4 * (size_t)words32(g->w));
  *g = (struct arg){1, c->nconst, w};
  c->nconst += words32(w);
  return 0;
}

/* an argument: ["r", name], ["k", constant], ["n", index]. *k = 1 if it is a constant, which has no width */
static int argument(fnxrt *rt, struct cones *c, const struct derived *x, uint32_t count, uint32_t i, struct arg *g, int *k) {
  const char *name = rt->reg[x->reg].name, *t, *s;
  uint32_t a, b, n;
  *k = 0;
  if (!i || X(i).type != J_LIST || X(i).n != 2) return INVALID("derived %.300s: argument that is not a pair", name);
  a = fnx_json_child(D, i);
  b = X(a).next;
  if (text(rt, a, name, &t)) return -1;
  if (!strcmp(t, "k")) {
    *k = 1;
    return constant(rt, c, b, name, g);
  }
  if (!strcmp(t, "n")) {
    const struct node *z;
    if (integer(rt, b, "derived, node", 0, (int64_t)count - 1, &n)) return -1;
    z = &rt->nodes[x->nodes + n];
    *g = fnx_op_rule(z->op) == RULE_CONST ? (struct arg){1, z->off, z->w} : (struct arg){0, z->off, z->w};
    return 0;
  }
  if (!strcmp(t, "r")) {
    const struct name *y;
    struct fetch *p = &rt->fetch[c->nfetch];
    struct chip_reg *r;
    int h;
    if (text(rt, b, name, &s)) return -1;
    if ((h = lookup(rt, FNXRT_STATE, s)) < 0 || (y = &rt->names[h])->type == FNXRT_MEMORY)
      return INVALID("derived %.300s: reads %.300s, which is not a register", name, s);
    *p = y->type == FNXRT_PART ? (struct fetch){0, c->off, rt->parts[y->i].bit, rt->parts[y->i].w} : (struct fetch){0, c->off, 0, rt->reg[y->i].w};
    r = &rt->reg[y->type == FNXRT_PART ? rt->parts[y->i].reg : y->i];
    if (r->derived && r->cache == SIZE_MAX) return INVALID("derived %.300s: reads %.300s, which comes later or is itself (ISA §8)", name, s);
    if (r->cache == SIZE_MAX) {
      r->cache = rt->ncache;
      rt->ncache += words32(r->w);
      rt->used[rt->nused++] = (uint32_t)(r - rt->reg);
    }
    p->cache = r->cache;
    *g = (struct arg){0, c->off, p->w};
    c->off += words32(p->w);
    c->nfetch++;
    return 0;
  }
  return INVALID("derived %.300s: argument \"%.20s\" unknown", name, t);
}

/* level of a cone: one more than the highest of the derived registers it reads */
static uint32_t level(const fnxrt *rt, const struct derived *x, const uint32_t *level_of) {
  uint32_t l = 0;
  for (size_t i = x->fetch; i < x->fetch + x->nfetch; i++)
    if (level_of[rt->fetch[i].cache] > l) l = level_of[rt->fetch[i].cache];
  return l + 1;
}

/* the widths that the FNX-IR rule wants (fase1/fnxir/fnx.py, _controlla_larghezze). The constants take theirs from there */
static int widths(fnxrt *rt, struct cones *c, const struct node *z, uint32_t i, struct arg *g, const int *k, const char *name) {
  int rule = fnx_op_rule(z->op);
  uint32_t wants[3] = {0, 0, 0};                /* 0: any */
  switch (rule) {
  case RULE_SAME: wants[0] = wants[1] = z->w; break;
  case RULE_SHIFT: wants[0] = z->w; break;
  case RULE_MUX: wants[0] = 1; wants[1] = wants[2] = z->w; break;
  case RULE_COMPARE: case RULE_SIGNED:
    if (z->w != 1) return INVALID("derived %.300s, node %u: a comparison has 1 bit", name, i);
    if (k[0] && k[1]) {
      if (rule == RULE_SIGNED) return INVALID("derived %.300s, node %u: signed comparison between two constants without a width", name, i);
    } else wants[0] = wants[1] = g[k[0] ? 1 : 0].w;
    break;
  case RULE_SLICE:
    if (!k[0] && (uint64_t)z->i0 + z->w > g[0].w) return INVALID("derived %.300s, node %u: extract outside the value", name, i);
    break;
  case RULE_REPL:
    if (k[0]) return INVALID("derived %.300s, node %u: repl of a constant without a width", name, i);
    if (z->w % g[0].w) return INVALID("derived %.300s, node %u: repl with a width that is not a multiple", name, i);
    break;
  }
  for (uint32_t a = 0; a < z->nargs; a++) {
    if (!wants[a]) continue;
    if (k[a] ? widen(rt, c, &g[a], wants[a], name) : 0) return -1;
    if (g[a].w != wants[a]) return INVALID("derived %.300s, node %u: %u bits instead of %u", name, i, g[a].w, wants[a]);
  }
  return 0;
}

static int one_node(fnxrt *rt, struct cones *c, struct derived *x, uint32_t i, uint32_t v) {
  const char *name = rt->reg[x->reg].name, *s;
  struct node *z = &rt->nodes[c->nnodes];
  uint32_t a, w, args, ints, k, sum = 0;
  struct arg *g = &rt->args[c->nargs];
  int rule, kk[3] = {0, 0, 0};
  if (X(v).type != J_LIST || X(v).n != 4) return INVALID("derived %.300s, node %u: [operation, width, arguments, integers] is needed", name, i);
  a = fnx_json_child(D, v);
  w = X(a).next;
  args = X(w).next;
  ints = X(args).next;
  if (text(rt, a, name, &s) || integer(rt, w, "derived, width of a node", 1, MAX_WIDTH, &z->w)) return -1;
  if ((z->op = fnx_op_find(s)) < 0) return INVALID("derived %.300s, node %u: there is no operation %.40s", name, i, s);
  if (z->w > MAX_NODE_WIDTH) return fnx_error(rt, FNXRT_EUNSUITABLE, "derived %.300s, node %u: %u bits, this library can handle %u", name, i, z->w, MAX_NODE_WIDTH), -1;
  rule = fnx_op_rule(z->op);
  if (X(args).type != J_LIST || X(ints).type != J_LIST || (fnx_op_args(z->op) >= 0 ? X(args).n != (uint32_t)fnx_op_args(z->op) : !X(args).n) ||
      X(ints).n != (rule == RULE_CONST || rule == RULE_SLICE)) return INVALID("derived %.300s, node %u: wrong arguments of %s", name, i, s);
  z->args = c->nargs;
  z->nargs = X(args).n;
  c->nargs += z->nargs;
  if (z->w > c->w) c->w = z->w;
  if (rule == RULE_CONST) {
    struct arg q;
    if (constant(rt, c, fnx_json_child(D, ints), name, &q) || widen(rt, c, &q, z->w, name)) return -1;
    z->off = q.off;
    c->nnodes++;
    return 0;
  }
  if (rule == RULE_SLICE && integer(rt, fnx_json_child(D, ints), "derived, extract", 0, UINT32_MAX, &z->i0)) return -1;
  k = fnx_json_child(D, args);
  for (uint32_t q = 0; q < z->nargs; q++, k = X(k).next) {
    int is_const;
    if (argument(rt, c, x, i, k, &g[q], &is_const)) return -1;
    if (rule == RULE_CONCAT) {
      if (is_const) return INVALID("derived %.300s, node %u: concat of a constant without a width", name, i);
      if (g[q].w > z->w - sum) return INVALID("derived %.300s, node %u: concat wider than %u bits", name, i, z->w);
      sum += g[q].w;
    } else kk[q] = is_const;
  }
  if (rule == RULE_CONCAT ? sum != z->w : 0) return INVALID("derived %.300s, node %u: concat of %u bits instead of %u", name, i, sum, z->w);
  if (rule != RULE_CONCAT && widths(rt, c, z, i, g, kk, name)) return -1;
  z->off = c->off;
  c->off += words32(z->w);
  c->nnodes++;
  return 0;
}

static int one_derived(fnxrt *rt, struct cones *c, uint32_t v) {
  struct derived *x = &rt->der[rt->nder];
  const char *s, *name;
  uint32_t nodes, i = 0;
  int k;
  if (text(rt, fnx_json_find(D, v, "registro"), "derivati", &name) || text(rt, fnx_json_find(D, v, "memoria"), "derivati", &s)) return -1;
  x->reg = rt->names[lookup(rt, FNXRT_STATE, name)].i;          /* already checked */
  if ((k = lookup(rt, FNXRT_STATE, s)) < 0 || rt->names[k].type != FNXRT_MEMORY) return INVALID("derived %.300s: %.300s is not a memory", name, s);
  x->mem = rt->names[k].i;
  if (rt->mem[x->mem].w != rt->reg[x->reg].w) return INVALID("derived %.300s: it has %u bits and the memory %u", name, rt->reg[x->reg].w, rt->mem[x->mem].w);
  if (find_typed(rt, v, name, "nodi", J_LIST, &nodes)) return -1;
  x->nodes = c->nnodes;
  x->fetch = c->nfetch;
  c->off = 0;
  for (uint32_t z = fnx_json_child(D, nodes); z; z = X(z).next)
    if (one_node(rt, c, x, i++, z)) return -1;
  if (argument(rt, c, x, i, fnx_json_find(D, v, "indirizzo"), &x->addr, &k)) return -1;
  x->nnodes = c->nnodes - x->nodes;
  x->nfetch = c->nfetch - x->fetch;
  if (c->off > rt->ncalc) rt->ncalc = c->off;
  rt->reg[x->reg].cache = rt->ncache;           /* from here on the later cones can read it */
  rt->ncache += words32(rt->reg[x->reg].w);
  rt->nder++;
  return 0;
}

static int derived_regs(fnxrt *rt, uint32_t o) {
  struct cones c = {0};
  size_t nnodes = 0, nargs = 0, nmem = 0, nder;
  uint32_t *level_of, l = 0;
  if (!o) return 0;
  if (X(o).type != J_LIST) return INVALID("derivati: a list is needed");
  if (!(nder = X(o).n)) return 0;
  for (uint32_t v = fnx_json_child(D, o); v; v = X(v).next) {       /* marks the derived registers and counts the room for nodes and arguments */
    uint32_t nodes = fnx_json_find(D, v, "nodi");
    const char *s;
    int h;
    if (text(rt, fnx_json_find(D, v, "registro"), "derivati", &s)) return -1;
    if ((h = lookup(rt, FNXRT_STATE, s)) < 0 || rt->names[h].type != FNXRT_REGISTER) return INVALID("derived %.300s: it is not a register", s);
    if (rt->reg[rt->names[h].i].derived) return INVALID("derived %.300s appears twice", s);
    rt->reg[rt->names[h].i].derived = 1;
    nmem += rt->reg[rt->names[h].i].np;
    nargs++;                                    /* the address */
    for (uint32_t z = nodes ? fnx_json_child(D, nodes) : 0; z; z = X(z).next, nnodes++)
      for (uint32_t a = fnx_json_child(D, z); a; a = X(a).next)
        if (X(a).type == J_LIST) nargs += X(a).n;
  }
  rt->der = calloc(nder, sizeof *rt->der);
  rt->order = calloc(nder, sizeof *rt->order);
  rt->nodes = calloc(nnodes + 1, sizeof *rt->nodes);
  rt->args = calloc(nargs, sizeof *rt->args);
  rt->fetch = calloc(nargs, sizeof *rt->fetch);
  rt->used = calloc(rt->nreg, sizeof *rt->used);
  rt->lmem.x = calloc(nmem, sizeof *rt->lmem.x);
  if (!rt->der || !rt->order || !rt->nodes || !rt->args || !rt->fetch || !rt->used || !rt->lmem.x) return fnx_no_memory(rt), -1;
  for (uint32_t v = fnx_json_child(D, o); v; v = X(v).next)
    if (one_derived(rt, &c, v)) return -1;
  rt->cache = malloc(4 * (rt->ncache + 1));
  rt->calc = malloc(4 * (rt->ncalc + fnx_op_scratch(c.w) + 1));
  level_of = calloc(rt->ncache + 1, sizeof *level_of); /* level of whoever sits in that place of the cache: 0 if it is not a derived register */
  if (!rt->cache || !rt->calc || !level_of) {
    free(level_of);
    return fnx_no_memory(rt), -1;
  }
  for (size_t i = 0; i < rt->nder; i++) {
    struct derived *x = &rt->der[i];
    x->level = level_of[rt->reg[x->reg].cache] = level(rt, x, level_of);
    if (x->level > l) l = x->level;
  }
  free(level_of);
  for (size_t n = 0, v = 1; v <= l; v++)        /* in file order inside each level */
    for (size_t i = 0; i < rt->nder; i++)
      if (rt->der[i].level == v) rt->order[n++] = (uint32_t)i;
  return 0;
}

/* ---- opening ---- */
/* a whole file. The first byte is read right away as a trial: of a folder ftell gives a meaningless length */
static int read_file(fnxrt *rt, const char *program, const char *suffix, char **t, size_t *n) {
  size_t m = strlen(program) + strlen(suffix) + 1;
  char *name = malloc(m);
  FILE *f;
  long length = -1;
  int e = FNXRT_OK;
  if (!name) return fnx_no_memory(rt);
  snprintf(name, m, "%s%s", program, suffix);
  if (!(f = fopen(name, "rb")) || fseek(f, 0, SEEK_END) || (length = ftell(f)) < 0 || fseek(f, 0, SEEK_SET) || (length && fgetc(f) == EOF) || fseek(f, 0, SEEK_SET))
    e = fnx_error(rt, FNXRT_EFILE, "%.400s: cannot be read", name);
  else if (!(*t = malloc((size_t)length + 1))) e = fnx_no_memory(rt);
  else {
    *n = (size_t)length;
    if (fread(*t, 1, *n, f) != *n) e = fnx_error(rt, FNXRT_EFILE, "%.400s: cannot be read to the end", name);
  }
  if (f) fclose(f);
  free(name);
  return e;
}

static void sum_of(const char *t, size_t n, char *hex) {        /* 65 characters */
  struct sha256 h;
  uint8_t sum[32];
  fnx_sha256_start(&h);
  fnx_sha256_add(&h, t, n);
  fnx_sha256_finish(&h, sum);
  for (int i = 0; i < 32; i++) snprintf(hex + 2 * i, 3, "%02x", sum[i]);
}
static uint64_t *words64(fnxrt *rt, const char *t, size_t n) {  /* 64-bit words, lowest byte first, on any machine */
  uint64_t *x = malloc(n + 8);
  if (!x) fnx_no_memory(rt);
  for (size_t k = 0; x && k < n / 8; k++) {
    uint64_t w = 0;
    for (int b = 7; b >= 0; b--) w = w << 8 | (uint8_t)t[8 * k + (size_t)b];
    x[k] = w;
  }
  return x;
}

/* the cores, and the programs one after the other in the binary file (ISA §8) */
static int core(fnxrt *rt, struct map *m, uint32_t o, size_t ninstr) {
  size_t expected = 0;
  for (uint32_t k = fnx_json_child(D, o); k; k = X(k).next) {
    uint32_t f, c, i, n;
    if (field(rt, k, "core", "fpga", 0, (int64_t)m->F - 1, &f) || field(rt, k, "core", "core", 0, (int64_t)m->core - 1, &c) ||
        field(rt, k, "core", "inizio", 0, UINT32_MAX, &i) || field(rt, k, "core", "lunghezza", 0, UINT32_MAX, &n)) return -1;
    if (m->present[f * m->core + c]) return INVALID("core [%u, %u] appears twice", f, c);
    m->present[f * m->core + c] = 1;
    if (i != expected || n > ninstr - expected) return INVALID("core [%u, %u]: its program does not follow the previous one, or goes past the end of the binary file", f, c);
    expected += n;
  }
  if (expected != ninstr) return INVALID("the binary file has %zu extra instructions", ninstr - expected);
  return 0;
}

/* the lanes of isa 5 (corsia-v4/CORSIA-v4.md §7): their words are in a third file, eight programs for each lane, one after the other */
static int lanes(fnxrt *rt, struct map *m, const char *program) {
  uint32_t list, slots, x, f, i, k;
  size_t n, expected = 0;
  const char *s;
  char *t = NULL, hex[65];
  int e;
  if (find_typed(rt, 0, "program", "Lf", J_INTEGER, &x) || find_typed(rt, 0, "program", "Sc", J_INTEGER, &x) || find_typed(rt, 0, "program", "Pc", J_INTEGER, &x) ||
      find_typed(rt, 0, "program", "corsie", J_LIST, &list) || text(rt, fnx_json_find(D, 0, "corsia_sha256"), "corsia_sha256", &s)) return -1;
  if (!(m->lane = calloc(m->F, 1))) return fnx_no_memory(rt), -1;
  if (!(e = read_file(rt, program, ".fnxc.bin", &t, &n))) {
    sum_of(t, n, hex);
    e = !(rt->lane = words64(rt, t, n));
  }
  free(t);
  if (e) return -1;
  if (n % 16 || strcmp(s, hex)) return INVALID("the file of the lane is not the one written with this JSON (corsia_sha256)");
  rt->nlane = n / 16;
  for (uint32_t l = fnx_json_child(D, list); l; l = X(l).next) {
    if (field(rt, l, "lane", "fpga", 0, (int64_t)m->F - 1, &f) || find_typed(rt, l, "lane", "posti", J_LIST, &slots)) return -1;
    if (m->lane[f]) return INVALID("FPGA %u has two lanes", f);
    m->lane[f] = 1;
    if (X(slots).n != LANE_SLOTS) return INVALID("lane of FPGA %u: %u slots instead of %u", f, X(slots).n, LANE_SLOTS);
    for (x = fnx_json_child(D, slots); x; x = X(x).next) {
      if (X(x).type != J_LIST || X(x).n != 2) return INVALID("lane of FPGA %u: a slot is [start, words]", f);
      if (integer(rt, k = fnx_json_child(D, x), "a slot of the lane", 0, UINT32_MAX, &i) || integer(rt, X(k).next, "a slot of the lane", 0, UINT32_MAX, &k)) return -1;
      if (i != expected || k > rt->nlane - expected) return INVALID("lane of FPGA %u: a program does not follow the previous one, or goes past the end of the file", f);
      expected += k;
    }
  }
  if (expected != rt->nlane) return INVALID("the file of the lane has %zu extra words", rt->nlane - expected);
  return 0;
}

static int document(fnxrt *rt, struct map *m, const char *program, size_t ninstr) {
  static const char *const required[] = {"registri", "uscite", "memorie", "ingressi"};
  uint32_t v, isa, nx, ny, k, o[4], p = fnx_json_find(D, 0, "pacchi"), list;
  size_t nplaces = 0, mt = 16, ms = 16;
  if (X(0).type != J_OBJECT) return INVALID("the document is not an object");
  if (field(rt, 0, "program", "isa", 0, INT32_MAX, &isa)) return -1;
  if (isa == 105) return fnx_error(rt, FNXRT_EUNSUITABLE, "isa 105: the lane together with first contents of the memories (images), not handled here"), -1;
  if (isa != 4 && isa != 5 && isa != 104) return INVALID("isa %u: 4 is needed, or 5, or 104", isa);
  rt->with_images = isa == 104;
  if (field(rt, 0, "program", "voli", 1, 2, &v)) return -1;
  if (v != 1) return fnx_error(rt, FNXRT_EUNSUITABLE, "voli = %u: this library only handles 1", v), -1;
  if (field(rt, 0, "program", "F", 1, 8, &m->F) || field(rt, 0, "program", "NX", 1, 2048, &nx) || field(rt, 0, "program", "NY", 1, 2048, &ny) ||
      field(rt, 0, "program", "R", 1, 2048, &m->R) || field(rt, 0, "program", "W", 1, 32768, &m->W)) return -1;
  if (nx * ny > 2048) return INVALID("NX x NY = %u: more than 2048 cores", nx * ny);
  m->core = nx * ny;
  if (isa == 5 && m->core > 2047) return INVALID("NX x NY = %u: with the lane at most 2047 cores", m->core);
  if (!(m->present = calloc((size_t)m->F * m->core, 1))) return fnx_no_memory(rt), -1;
  if (find_typed(rt, 0, "program", "core", J_LIST, &list) || core(rt, m, list, ninstr)) return -1;
  if (isa == 5 && lanes(rt, m, program)) return -1;
  for (int i = 0; i < 4; i++)
    if (find_typed(rt, 0, "program", required[i], J_OBJECT, &o[i])) return -1;
  if (p && X(p).type != J_OBJECT) return INVALID("pacchi: an object is needed");
  for (uint32_t i = 0; i < 2; i++)              /* how many places in all: at most one for each list of three */
    for (k = o[i] + 1; k < (X(o[i]).next ? X(o[i]).next : D->n); k++) nplaces += X(k).type == J_LIST && X(k).n == 3;
  while (ms < 2 * nplaces) ms *= 2;
  while (mt < 2 * ((size_t)X(o[0]).n + X(o[1]).n + X(o[2]).n + X(o[3]).n + (p ? X(p).n : 0))) mt *= 2;
  rt->reg = calloc((size_t)X(o[0]).n + 1, sizeof *rt->reg);
  rt->outs = calloc((size_t)X(o[1]).n + 1, sizeof *rt->outs);
  rt->mem = calloc((size_t)X(o[2]).n + 1, sizeof *rt->mem);
  rt->ins = calloc((size_t)X(o[3]).n + 1, sizeof *rt->ins);
  rt->parts = calloc((p ? (size_t)X(p).n : 0) + 1, sizeof *rt->parts);
  rt->places = calloc(nplaces + 1, sizeof *rt->places);
  rt->names = calloc(mt / 2, sizeof *rt->names);
  rt->tab = calloc(mt, sizeof *rt->tab);
  m->state.x = calloc(ms, sizeof *m->state.x);
  if (!rt->reg || !rt->outs || !rt->mem || !rt->ins || !rt->parts || !rt->places || !rt->names || !rt->tab || !m->state.x) return fnx_no_memory(rt), -1;
  rt->mtab = mt;
  m->state.m = ms;
  return registers(rt, m, o[0]) || parts(rt, p) || outputs(rt, m, o[1]) || memories(rt, m, o[2]) || inputs(rt, o[3]) ||
         conditions(rt, fnx_json_find(D, 0, "condizioni")) || derived_regs(rt, fnx_json_find(D, 0, "derivati")) || images(rt) ? -1 : 0;
}

static int open_program(fnxrt *rt, const char *program) {
  struct map m = {0};
  struct sha256 h;
  char *t = NULL, err_text[FNX_TEXT + 1] = "", hex[65];
  const char *s;
  size_t n, nbin;
  uint32_t i;
  int e;
  if ((e = read_file(rt, program, ".fnxp.json", &rt->json, &n)) || (e = read_file(rt, program, ".fnxp.bin", &t, &nbin))) {
    free(t);
    return e;
  }
  sum_of(t, nbin, hex);
  rt->instr = words64(rt, t, nbin);
  free(t);
  if (!rt->instr) return rt->code;
  fnx_sha256_start(&h);                             /* the fingerprint of the program: the JSON holds the sha256 of the binary */
  fnx_sha256_add(&h, rt->json, n);
  fnx_sha256_finish(&h, rt->fingerprint);
  if ((e = fnx_json_parse(D, rt->json, n, err_text, sizeof err_text)))
    return e == 2 ? fnx_no_memory(rt) : fnx_error(rt, FNXRT_EPROGRAM, "%s", err_text);
  if (nbin % 8 || !(i = fnx_json_find(D, 0, "bin_sha256")) || text(rt, i, "bin_sha256", &s) || strcmp(s, hex))
    return fnx_error(rt, FNXRT_EPROGRAM, "the binary file is not the one written with this JSON (bin_sha256)");
  e = document(rt, &m, program, nbin / 8) ? 1 : 0;
  free(m.present);
  free(m.lane);
  free(m.state.x);
  if (e) return rt->code;
  if (rt->lane && !rt->s.lane) return fnx_error(rt, FNXRT_EUNSUITABLE, "isa 5: this backend does not take a program with the lane");
  if (rt->lane && (e = rt->s.lane(rt->s.x, rt->lane, rt->nlane, err_text))) return fnx_backend_failed(rt, e, "the backend does not accept the lane", err_text);
  if ((e = rt->s.program(rt->s.x, D, rt->instr, nbin / 8, err_text))) return fnx_backend_failed(rt, e, "the backend does not accept the program", err_text);
  for (i = 0; i < rt->nouts; i++) {
    rt->outs[i].bench = rt->s.arrives && !rt->s.arrives(rt->s.x, i) ? FNXRT_NO_PLACE : rt->nwout;
    if (rt->outs[i].bench != FNXRT_NO_PLACE) rt->nwout += words32(rt->outs[i].w);
  }
  s = rt->s.warnings ? rt->s.warnings(rt->s.x) : NULL;
  rt->warnings = all_warnings(rt, s ? s : "");
  rt->group = malloc(4 * MAX_WORDS);
  rt->touched = calloc((size_t)rt->nreg + 1, sizeof *rt->touched);
  rt->held = calloc(rt->nwin + 1, sizeof *rt->held);
  rt->last = calloc(rt->nwin + 1, sizeof *rt->last);
  if (!rt->warnings || !rt->group || !rt->touched || !rt->held || !rt->last) return fnx_no_memory(rt);
  return 0;
}

int fnxrt_open(fnxrt **out, const char *program, const fnx_backend *backend) {
  fnxrt *rt;
  int e;
  if (!out) return FNXRT_EARGUMENT;
  if (!(rt = *out = calloc(1, sizeof *rt))) return FNXRT_EMEMORY;
  if (!program || !backend || !backend->program || !backend->load || !backend->read || !backend->write || !backend->write_cycle ||
      !backend->held_inputs || !backend->run) return fnx_error(rt, FNXRT_EARGUMENT, "the name of the program, the backend or one of its functions is missing");
  rt->s = *backend;
  if ((e = open_program(rt, program))) return e;
  rt->cond = MUST_LOAD;
  return FNXRT_OK;
}

void fnxrt_close(fnxrt *rt) {
  if (!rt || rt->inside) return;
  fnx_json_free(&rt->doc);
  free(rt->json); free(rt->warnings); free(rt->instr); free(rt->lane);
  for (uint32_t i = 0; rt->mem && i < rt->nmem; i++) free(rt->mem[i].image), free(rt->mem[i].pieces);
  free(rt->reg); free(rt->parts); free(rt->mem); free(rt->outs); free(rt->ins); free(rt->places); free(rt->names); free(rt->tab);
  free(rt->der); free(rt->order); free(rt->nodes); free(rt->args); free(rt->fetch); free(rt->constants); free(rt->calc); free(rt->cache);
  free(rt->used); free(rt->lmem.x); free(rt->group); free(rt->touched); free(rt->outside); free(rt->held); free(rt->last); free(rt->queue.v);
  free(rt);
}

const char *fnxrt_error(const fnxrt *rt) { return rt ? rt->text : "host memory exhausted"; }
const char *fnxrt_warnings(const fnxrt *rt) { return rt->warnings ? rt->warnings : ""; }
uint64_t fnxrt_cycle(const fnxrt *rt) { return rt->j; }

int fnxrt_set(fnxrt *rt, int what, uint64_t value) {
  if (rt->inside) return fnx_ready(rt, 0);
  if (what != FNXRT_CHUNK || !value || value > UINT32_MAX) return fnx_error(rt, FNXRT_EARGUMENT, "a chunk of a run goes from 1 to 2^32 - 1 cycles");
  rt->chunk = (uint32_t)value;
  return FNXRT_OK;
}

int fnxrt_count(const fnxrt *rt) { return rt->cond == BROKEN ? 0 : (int)rt->nnames; }
int fnxrt_find(const fnxrt *rt, int scope, const char *name) { return rt->cond == BROKEN || !name ? -1 : lookup(rt, scope, name); }
int fnxrt_condition(const fnxrt *rt, const char *name) {
  for (int i = 0; name && rt->cond != BROKEN && i < rt->ncnd; i++)
    if (!strcmp(name, rt->cnd[i])) return i;
  return -1;
}
int fnxrt_info(const fnxrt *rt, int h, fnxrt_info_t *o) {
  const struct name *n;
  if (h < 0 || h >= fnxrt_count(rt) || !o) return FNXRT_EARGUMENT;
  n = &rt->names[h];
  *o = (fnxrt_info_t){n->name, n->scope, n->type, 0, 1, FNXRT_NO_PLACE, 0};
  switch (n->type) {
  case FNXRT_REGISTER: o->width = rt->reg[n->i].w; o->derived = rt->reg[n->i].derived; break;
  case FNXRT_PART: o->width = rt->parts[n->i].w; o->derived = rt->reg[rt->parts[n->i].reg].derived; break;
  case FNXRT_MEMORY: o->width = rt->mem[n->i].w; o->depth = rt->mem[n->i].entries; break;
  case FNXRT_PORT_IN: o->width = rt->ins[n->i].w; o->place = rt->ins[n->i].bench; break;
  default: o->width = rt->outs[n->i].w; o->place = rt->outs[n->i].bench;
  }
  return FNXRT_OK;
}
size_t fnxrt_input_words(const fnxrt *rt) { return rt->nwin; }
size_t fnxrt_output_words(const fnxrt *rt) { return rt->nwout; }
