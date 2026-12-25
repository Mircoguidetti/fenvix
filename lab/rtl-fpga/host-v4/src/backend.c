/* The functions that the core of the host program calls (runtime-host/include/fnx_backend.h), except the run (run.c). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "internal.h"

#define ATTEMPTS 3

static void forget(fnx_v4 *v) {                 /* the program that was open */
  v4_free_pool(&v->pool);
  free(v->warnings);
  memset((char *)v + offsetof(fnx_v4, pool), 0, offsetof(fnx_v4, j) - offsetof(fnx_v4, pool));
}

static int run_memory(fnx_v4 *v) {
  const struct program *p = &v->p;
#define NEW(x, n) do { if (!((x) = v4_new(v, &v->pool, (n), sizeof *(x)))) return FNXRT_EMEMORY; } while (0)
  NEW(v->to_host, p->nb);
  NEW(v->from_host, p->nb);
  NEW(v->order, p->nb);
  NEW(v->flying, p->nb);
  NEW(v->group, p->in.words32);
  for (uint32_t i = 0; i < p->nb; i++) {
    if (p->b[i].from == V4_HOST) v->from_host[v->nfrom_host++] = i;
    if (p->b[i].to == V4_HOST) {
      v->order[i] = v->nto_host;
      v->to_host[v->nto_host++] = i;
    }
  }
  for (uint32_t i = 0; i < SLOTS; i++) {
    NEW(v->slot[i].has, v->nto_host);
    NEW(v->slot[i].val, p->out.words32);
  }
  return 0;
}

static int program(void *x, const struct fnx_json *doc, const uint64_t *instructions, size_t n, char *err) {
  fnx_v4 *v = x;
  int e;
  v->err = err;
  /* always from a reset: the batches of the program before are counted by its tables; a program that collects nothing leaves behind a count of
     periods (rel, fnx4_raccolta.sv) that would start the collection of this one while it is being loaded; and a core can be read only with the
     engine stopped, while whoever used the machine before may have left it running */
  v->clean = 0;
  forget(v);
  if (!(e = v4_check(v, doc, instructions, n)) && !(e = v->port.reset(v->port.x, err))) v->clean = 1;
  if (!e && !(e = v4_tables(v)) && !(e = v4_places(v))) e = run_memory(v);
  if (e) forget(v);
  return e;
}
static const char *warnings(void *x) { return ((fnx_v4 *)x)->warnings; }

/* ---- loading ---- */
static int load_once(fnx_v4 *v) {
  const struct program *p = &v->p;
  if (!v->clean) TRY(v->port.reset(v->port.x, v->err));
  v->clean = 0;                                 /* until everything has gone well */
  memset(v->flying, 0, p->nb * sizeof *v->flying);
  for (uint32_t f = 0; f < p->F; f++) {
    struct sizes s;
    TRY(v4_read_sizes(v, f, &s));
    if (memcmp(&s, &v->size, sizeof s)) return v4_fail(v, FNXRT_EBACKEND, "FPGA %u: the core is not the one of when the program was opened", f);
  }
  for (uint32_t f = 0; f < p->F; f++) TRY(v4_write_image(v, f, v->run));
  TRY(v4_errors(v));
  for (uint32_t i = 0; i < SLOTS; i++) v4_empty(v, &v->slot[i]);
  v->clean = 1;
  v->j = 0;
  return 0;
}
static int load(void *x, char *err) {
  fnx_v4 *v = x;
  char first[FNX_TEXT];
  size_t n;
  int e = 0;
  v->err = err;
  if (v->clean && v4_drain(v)) v->clean = 0;
  for (int i = 0; i < ATTEMPTS; i++) {
    if (!(e = load_once(v)) || e == FNXRT_EMEMORY) return e;
    if (!i) memcpy(first, err, sizeof first);
  }
  n = strlen(err);                              /* the first error is the cause: a reset that fails later must not hide it */
  if (strcmp(first, err)) snprintf(err + n, FNX_TEXT - n, "; at the first attempt: %s", first);
  return e;
}

/* ---- state, with the engine stopped ---- */
#define PIECE 512u
#define STATE_BITS 17           /* the widest word of a core: a register, {C, V} */
static int read_words(void *x, uint32_t fpga, uint32_t a, uint32_t *d, uint32_t n, char *err) {
  fnx_v4 *v = x;
  uint64_t w[PIECE];
  v->err = err;
  for (uint32_t i = 0, k; i < n; i += k) {
    k = n - i < PIECE ? n - i : PIECE;
    TRY(v->port.read(v->port.x, fpga, a + i, w, k, err));
    for (uint32_t q = 0; q < k; q++) {
      if (w[q] >> STATE_BITS) {                 /* a read that has not been answered in time comes back as all ones, and nobody says so */
        TRY(v->port.check(v->port.x, err));
        return v4_fail(v, FNXRT_EMACHINE, "FPGA %u: %#llx read at %#x of a core: it does not answer", fpga, (unsigned long long)w[q], a + i + q);
      }
      d[i + q] = (uint32_t)w[q];
    }
  }
  return 0;
}
static int write_words(void *x, uint32_t fpga, uint32_t a, const uint32_t *d, uint32_t n, char *err) {
  fnx_v4 *v = x;
  uint64_t w[PIECE];
  for (uint32_t i = 0, k; i < n; i += k) {
    k = n - i < PIECE ? n - i : PIECE;
    for (uint32_t q = 0; q < k; q++) w[q] = d[i + q];
    TRY(v->port.write(v->port.x, fpga, a + i, w, k, err));
  }
  return 0;
}
static int write_cycle(void *x, uint64_t j, char *err) {
  fnx_v4 *v = x;
  const uint64_t low = (uint32_t)j, run = v->run;
  for (uint32_t f = 0; f < v->p.F; f++) {
    TRY(v->port.write(v->port.x, f, V4_MACHINE(V4_Z_REG, V4_R_J), &low, 1, err));
    TRY(v->port.write(v->port.x, f, V4_MACHINE(V4_Z_REG, V4_R_RUN), &run, 1, err));
  }
  v->j = j;
  return 0;
}
/* both copies of each place (ISA §5.5) */
static int held_inputs(void *x, const uint32_t *val, char *err) {
  fnx_v4 *v = x;
  for (uint32_t i = 0; i < v->nfrom_host; i++) {
    const struct batch *b = &v->p.b[v->from_host[i]];
    for (const struct entry *e = b->e; e < b->e + b->n; e++) {
      const uint64_t w = val[v->p.in.x[e->name].off + e->word / 2] >> 16 * (e->word % 2) & 0xffff, two[2] = {w, w};
      for (uint32_t m = 0; m < e->nm; m++)
        TRY(v->port.write(v->port.x, b->to, V4_CORE(e->m[m].core, V4_SP_CTL, V4_CTL_MAILBOX + 2 * e->m[m].place), two, 2, err));
    }
  }
  return 0;
}

/* ---- opening and closing ---- */
int fnx_v4_open(fnx_v4 **v, const fnx_port *port, const fnx_v4_options *o) {
  if (!(*v = calloc(1, sizeof **v))) return FNXRT_EMEMORY;
  (*v)->port = *port;
  if (o) (*v)->o = *o;
  if (!(*v)->o.wait_ns) (*v)->o.wait_ns = 2000000000u;
  if (!(*v)->o.poll_ns) (*v)->o.poll_ns = 20000u;
  return 0;
}
void fnx_v4_backend(fnx_v4 *v, fnx_backend *b) {
  *b = (fnx_backend){.x = v, .program = program, .warnings = warnings, .load = load, .read = read_words, .write = write_words,
                     .write_cycle = write_cycle, .held_inputs = held_inputs, .run = v4_run, .place = v4_place, .outside = v4_outside,
                     .arrives = v4_arrives};
}
void fnx_v4_close(fnx_v4 *v) {
  if (!v) return;
  forget(v);
  free(v);
}
