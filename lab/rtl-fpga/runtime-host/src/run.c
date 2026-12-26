/* The run (ISA v4 §2.6, §5.5): split into chunks, with the bench and the queue of the groups already given (PROGETTO-runtime.md §3). */
#include "internal.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* a chunk of a run, as seen by the two functions that the backend calls */
struct chunk {
  fnxrt *rt;
  const fnxrt_bench *b;
  uint64_t j0, end;
  uint16_t mask;
  int streaming, reactive;
  uint64_t group, outputs;      /* the next cycle that the backend may ask for, and deliver */
  int halted;                   /* the conditions stopped the machine at cycle outputs - 1 */
  int failed;                   /* code of the bench error that the machine reached */
  int rules;                    /* code, if the backend broke its rules */
  uint64_t good;                /* cycles to count */
  uint32_t word;                /* of the last cycle counted */
  char text[600];
};

void fnx_empty_queue(struct queue *c) {
  c->first = c->n = 0;
  c->error = 0;
}

/* asks the bench for the group of cycle k, the first one not in the queue. If it goes wrong, the error stays at the end of the queue. The
 * room is taken before calling: a group given by the bench must not be lost */
static void ask(fnxrt *rt, const fnxrt_bench *b, uint64_t k) {
  struct queue *c = &rt->queue;
  uint32_t *v;
  if (c->first + c->n == c->cap) {
    if (c->first > c->cap / 2) {
      memmove(c->v, c->v + c->first * rt->nwin, 4 * c->n * rt->nwin);
      c->first = 0;
    } else {
      size_t cap = 2 * c->cap + 16;
      uint32_t *x = realloc(c->v, 4 * cap * rt->nwin + 4);
      if (!x) {
        c->error = FNXRT_EMEMORY;
        snprintf(c->text, sizeof c->text, "host memory exhausted");
        return;
      }
      c->v = x;
      c->cap = cap;
    }
  }
  v = c->v + (c->first + c->n) * rt->nwin;
  memset(v, 0, 4 * rt->nwin);
  if (b->inputs(b->x, k, v)) {
    c->error = FNXRT_EBENCH;
    snprintf(c->text, sizeof c->text, "the inputs function returned an error");
    return;
  }
  for (uint32_t i = 0; i < rt->nins; i++)
    if (too_wide(v + rt->ins[i].bench, rt->ins[i].w)) {
      c->error = FNXRT_EBENCH;
      snprintf(c->text, sizeof c->text, "input %.300s: bits set above the width %u", rt->ins[i].name, rt->ins[i].w);
      return;
    }
  c->n++;
}

static int rule(struct chunk *p, int code, const char *what, uint64_t k) {
  if (!p->rules) {
    p->rules = code;
    snprintf(p->text, sizeof p->text, "%s (cycle %llu)", what, (unsigned long long)k);
  }
  return 1;
}

static int give_group(void *n, uint64_t k, uint32_t *val) {
  struct chunk *p = n;
  fnxrt *rt = p->rt;
  if (p->rules) return 1;
  if (!p->streaming) return rule(p, FNXRT_EBACKEND, "the backend asks for a group in a run with held inputs", k);
  if (k != p->group || k == p->end) return rule(p, FNXRT_EBACKEND, "the backend asks for a group out of order or past the end", k);
  if (p->reactive && k != p->outputs) return rule(p, FNXRT_EBACKEND, "the backend asks for a group before giving the outputs of the previous cycle", k);
  p->group++;
  if (!p->failed) {
    uint64_t i = k - p->outputs;                /* the queue starts from the first cycle not done yet */
    if (i == rt->queue.n && !rt->queue.error) ask(rt, p->b, k);
    if (i < rt->queue.n) memcpy(rt->last, rt->queue.v + (rt->queue.first + (size_t)i) * rt->nwin, 4 * rt->nwin);
  }                                             /* after an error: the last good group is repeated */
  memcpy(val, rt->last, 4 * rt->nwin);
  return 0;
}

static int take_outputs(void *n, uint64_t k, const uint32_t *val, uint32_t word) {
  struct chunk *p = n;
  fnxrt *rt = p->rt;
  if (p->rules) return 1;
  if (k != p->outputs || k == p->end) return rule(p, FNXRT_EBACKEND, "the backend gives outputs out of order or past the end", k);
  if (p->halted) return rule(p, FNXRT_EBACKEND, "the backend gives outputs after the stop", k);
  if (p->streaming && k >= p->group) return rule(p, FNXRT_EBACKEND, "the backend gives the outputs of a cycle without its inputs", k);
  if (word >> rt->ncnd) return rule(p, FNXRT_EMACHINE, "the word of the conditions has one that the program does not have", k);
  p->outputs++;
  p->halted = (word & p->mask) != 0;
  if (p->failed) return 0;
  if (p->streaming) {
    if (!rt->queue.n) {                         /* the machine has reached the cycle of the error */
      p->failed = rt->queue.error;
      snprintf(p->text, sizeof p->text, "bench, inputs of cycle %llu: %s", (unsigned long long)k, rt->queue.text);
      return 0;
    }
    rt->queue.first++;
    rt->queue.n--;
  }
  for (uint32_t i = 0; i < rt->nouts; i++)
    if (rt->outs[i].bench != FNXRT_NO_PLACE && too_wide(val + rt->outs[i].bench, rt->outs[i].w)) {
      char what[400];
      snprintf(what, sizeof what, "output %.300s: bits set above the width", rt->outs[i].name);
      return rule(p, FNXRT_EMACHINE, what, k);
    }
  p->good++;
  p->word = word;
  if (p->b && p->b->outputs && p->b->outputs(p->b->x, k, val)) {
    p->failed = FNXRT_EBENCH;
    snprintf(p->text, sizeof p->text, "bench, outputs of cycle %llu: its function returned an error", (unsigned long long)k);
  }
  return 0;
}

/* are the held inputs all there? */
static int held_ready(fnxrt *rt) {
  if (fnxrt_queued_groups(rt))
    return fnx_error(rt, FNXRT_ESTATE, "there are %zu groups in the queue: a run with held inputs would lose them (fnxrt_drop_groups)", fnxrt_queued_groups(rt));
  for (uint32_t i = 0; i < rt->nins; i++)
    if (!rt->ins[i].given) return fnx_error(rt, FNXRT_ESTATE, "input %.300s: fnxrt_set_input is needed before a run with held inputs", rt->ins[i].name);
  return 0;
}

/* a chunk of N cycles. Adds the cycles to `o`; returns 0, or a code with the text */
static int one_chunk(fnxrt *rt, uint32_t N, uint16_t mask, const fnxrt_bench *b, fnxrt_outcome *o) {
  struct chunk p = {.rt = rt, .b = b, .j0 = rt->j, .end = rt->j + N, .mask = mask, .group = rt->j, .outputs = rt->j};
  fnx_run c;
  uint32_t done = 0;
  char text[FNX_TEXT + 1] = "";
  int e;
  p.streaming = b && b->inputs;
  p.reactive = p.streaming && b->reactive;
  if (p.streaming) {                            /* the first group before starting: an error here leaves everything as it is */
    if (!rt->queue.n && !rt->queue.error) ask(rt, b, rt->j);
    if (!rt->queue.n) {
      e = fnx_error(rt, rt->queue.error, "bench, inputs of cycle %llu: %s", (unsigned long long)rt->j, rt->queue.text);
      rt->queue.error = 0;                      /* given: whoever retries is asked for this cycle again */
      return e;
    }
    for (uint32_t i = 0; i < rt->nins; i++) rt->ins[i].given = 0;
  } else if (rt->held_dirty) {
    if ((e = rt->s.held_inputs(rt->s.x, rt->held, text))) return fnx_backend_failed(rt, e, "writing the held inputs", text);
    rt->held_dirty = 0;
  }
  c = (fnx_run){rt->j, N, mask, !p.streaming, p.reactive, &p, give_group, take_outputs};
  e = rt->s.run(rt->s.x, &c, &done, text);
  if (p.rules) return fnx_backend_failed(rt, p.rules, "run", p.text);
  if (e) return fnx_backend_failed(rt, e, "run", text);
  if (done != p.outputs - p.j0) return fnx_backend_failed(rt, FNXRT_EBACKEND, "run", "the backend counts different cycles from those it delivered");
  if (done != N && !p.halted) return fnx_backend_failed(rt, FNXRT_EBACKEND, "run", "ended early without a condition of the mask");
  rt->j += p.good;
  o->done += p.good;
  if (p.good) {
    o->word = rt->ncnd ? (int)p.word : -1;
    o->stopped = (p.word & mask) != 0;
  }
  if (p.failed) {
    rt->cond = MUST_RESTORE;
    fnx_empty_queue(&rt->queue);
    return fnx_error(rt, p.failed, "%s", p.text);
  }
  return 0;
}

int fnxrt_run(fnxrt *rt, uint64_t n, uint16_t mask, const fnxrt_bench *b, fnxrt_outcome *outcome) {
  fnxrt_outcome local, *o = outcome ? outcome : &local;
  uint32_t chunk;
  int e;
  *o = (fnxrt_outcome){0, 0, -1};
  if ((e = fnx_ready(rt, 0))) return e;
  if (mask >> rt->ncnd) return fnx_error(rt, FNXRT_EARGUMENT, "mask 0x%x: the program has %d conditions", mask, rt->ncnd);
  if (b && b->reactive && !b->inputs) return fnx_error(rt, FNXRT_EARGUMENT, "reactive bench without the inputs function");
  if (n > UINT64_MAX - rt->j) return fnx_error(rt, FNXRT_EARGUMENT, "the cycle number would go past 2^64");
  if (!n) return FNXRT_OK;
  if (!(b && b->inputs) && (e = held_ready(rt))) return e;
  chunk = rt->chunk ? rt->chunk : b && (b->inputs || b->outputs) ? 65536 : UINT32_MAX;
  rt->inside = 1;
  while (n && !o->stopped && !e) {
    uint64_t before = o->done;
    e = one_chunk(rt, n < chunk ? (uint32_t)n : chunk, mask, b, o);
    n -= o->done - before;
  }
  rt->inside = 0;
  return e;
}

int fnxrt_set_input(fnxrt *rt, int h, const uint32_t *val) {
  struct input *x;
  int e = fnx_ready(rt, 0);
  if (e) return e;
  if (h < 0 || h >= fnxrt_count(rt) || rt->names[h].scope != FNXRT_INPUT || !val) return fnx_error(rt, FNXRT_EARGUMENT, "number %d is not an input", h);
  x = &rt->ins[rt->names[h].i];
  if (too_wide(val, x->w)) return fnx_error(rt, FNXRT_EARGUMENT, "%.300s: bits set above the width %u", x->name, x->w);
  memcpy(rt->held + x->bench, val, 4 * (size_t)words32(x->w));
  x->given = rt->held_dirty = 1;
  return FNXRT_OK;
}

size_t fnxrt_queued_groups(const fnxrt *rt) { return rt->queue.n + (rt->queue.error != 0); }
int fnxrt_drop_groups(fnxrt *rt) {
  int e = fnx_ready(rt, 0);
  if (!e) fnx_empty_queue(&rt->queue);
  return e;
}

int fnxrt_load(fnxrt *rt) {
  char text[FNX_TEXT + 1] = "";
  struct list read = {0}, write = {0};
  int e = 0;
  if (rt->inside || rt->cond == BROKEN) return fnx_ready(rt, 0);
  if (rt->with_images) e = fnx_prepare_derived(rt, &read, &write, 0);
  if (!e && (e = rt->s.load(rt->s.x, text))) e = fnx_backend_failed(rt, e, "load", text);
  /* the images are written here, over what the backend has loaded: so a backend that knows nothing of them is good too */
  if (!e && rt->with_images && !(e = fnx_write_images(rt))) e = fnx_recompute(rt, &read, &write);
  free(read.x);
  free(write.x);
  if (e) return e;
  rt->j = 0;
  rt->cond = GOOD;
  fnx_empty_queue(&rt->queue);
  for (uint32_t i = 0; i < rt->nins; i++) rt->ins[i].given = 0;
  return FNXRT_OK;
}
