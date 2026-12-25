/* A run (ISA v4 §2.6, §5.5, §5.6): start, inputs, outputs, credits, stop, and what to do when nothing moves any more.
 * Cycles are counted here from the start of the run: cycle c is j0 + c of the chip. */
#include <stdio.h>
#include <string.h>
#include "internal.h"

#define QUIET 10u               /* times poll_ns: a silence that is worth a look at the registers */

struct run {
  fnx_v4 *v;
  const fnx_run *c;
  uint64_t delivered;           /* cycles given to the bench */
  uint64_t asked;               /* groups asked to the bench */
  uint64_t arrived;             /* one more than the last cycle of which something has arrived */
  uint64_t end;                 /* cycles of this run: N, until the word of the conditions says less */
  uint32_t unsent;              /* batches of the last group that have not left yet: the first ones of from_host */
  uint64_t moved, polled;       /* when: something moved, the registers were read */
  int busy;                     /* 1: this loop has moved something */
  int late;                     /* 1: the time is over once: at the second one it is an error */
  uint32_t seen[8][3];          /* state, j, t of each FPGA at the last look */
  uint32_t least;               /* cycles that all the FPGAs have finished, at the last look */
  int stopped;                  /* at the last look every FPGA was at the last cycle, and stopped */
};

#define PORT(f, ...) TRY(v->port.f(v->port.x, __VA_ARGS__, v->err))
static int get(fnx_v4 *v, uint32_t f, uint32_t reg, uint64_t *x) { return v->port.read(v->port.x, f, V4_MACHINE(V4_Z_REG, reg), x, 1, v->err); }
static int set(fnx_v4 *v, uint32_t f, uint32_t reg, uint64_t x) { return v->port.write(v->port.x, f, V4_MACHINE(V4_Z_REG, reg), &x, 1, v->err); }

int v4_errors(fnx_v4 *v) {
  static const char *const what[] = {"a command while it was running", "two messages on a link x", "two messages on a link y", "two arrivals in a core",
                                     "a core without its program", "a queue of XSENDs is full", "a value that was not there", "more than Q copies of a batch"};
  for (uint32_t f = 0; f < v->p.F; f++) {
    uint64_t e = 0;
    uint32_t bit = 0;
    TRY(get(v, f, V4_R_ERRORS, &e));
    if (!e) continue;
    TRY(v->port.check(v->port.x, v->err));      /* a card that no longer answers gives all ones: the backend knows it, and says what to do */
    while (bit < 7 && !(e >> bit & 1)) bit++;
    return v4_fail(v, FNXRT_EMACHINE, "FPGA %u: errors %02x of the machine: %s", f, (unsigned)e, what[bit]);
  }
  return v->port.check(v->port.x, v->err);
}

/* ---- credits ---- */
static int take_credits(fnx_v4 *v, int *some) {
  for (uint32_t f = 0; f < v->p.F; f++)
    for (;;) {
      uint16_t lot = 0;
      int got = 0;
      PORT(take_credit, f, &lot, &got);
      if (!got) break;
      if (lot >= v->p.nb || v->p.b[lot].from != V4_HOST || v->p.b[lot].to != f || !v->flying[lot])
        return v4_fail(v, FNXRT_EMACHINE, "FPGA %u gives back a credit of batch %u that nobody has spent", f, lot);
      v->flying[lot]--;
      *some = 1;
    }
  return 0;
}
static int give_back(fnx_v4 *v, uint32_t batch) { return v->port.give_back(v->port.x, v->p.b[batch].from, (uint16_t)v->p.b[batch].here, v->err); }

/* ---- what arrives ---- */
static int take_batch(struct run *r, uint32_t f) {
  fnx_v4 *v = r->v;
  const struct program *p = &v->p;
  const fnx_batch *m = &v->b;
  const struct batch *b = m->lot < p->nb ? &p->b[m->lot] : NULL;
  const uint64_t c = r->delivered + (uint32_t)(m->k - (uint32_t)(r->c->j0 + r->delivered));
  struct cycle *s = &v->slot[c % SLOTS];
  uint8_t *has;
  /* with the run before all that was for the host has arrived, so nothing old can be on its way: it would be an error, not a leftover */
  if (!b || b->to != V4_HOST || b->from != f || m->lines != b->rows)
    return v4_fail(v, FNXRT_EMACHINE, "FPGA %u sends batch %u of %u rows, which is not in the program", f, m->lot, m->lines);
  if (m->run != v->run) return v4_fail(v, FNXRT_EMACHINE, "FPGA %u, batch %u: it is of run %u, this is run %u", f, m->lot, m->run, v->run);
  if (c >= r->end || c >= r->delivered + AHEAD + (uint64_t)p->Q)
    return v4_fail(v, FNXRT_EMACHINE, "FPGA %u, batch %u: cycle %u cannot be, the next one to deliver is %u", f, m->lot, m->k, (uint32_t)(r->c->j0 + r->delivered));
  has = &s->has[v->order[m->lot]];
  if (*has) return v4_fail(v, FNXRT_EMACHINE, "FPGA %u, batch %u: cycle %u arrives twice", f, m->lot, m->k);
  if (b->type == T_STOP) {
    s->word = m->d[0];
    if (s->word & r->c->mask) r->end = c + 1;
  } else
    for (uint32_t i = 0; i < b->n; i++) s->val[p->out.x[b->e[i].name].off + b->e[i].word / 2] |= (uint32_t)m->d[i] << 16 * (b->e[i].word % 2);
  s->missing--;
  if (c + 1 > r->arrived) r->arrived = c + 1;
  if (r->arrived > r->end) return v4_fail(v, FNXRT_EMACHINE, "FPGA %u goes on after cycle %u, which stops the run", f, (uint32_t)(r->c->j0 + r->end - 1));
  *has = c < r->delivered + AHEAD ? 1 : 2;
  return *has == 1 ? give_back(v, m->lot) : 0;
}
static int take_batches(struct run *r) {
  fnx_v4 *v = r->v;
  for (uint32_t f = 0; f < v->p.F; f++)
    for (;;) {
      int got = 0;
      PORT(receive, f, &v->b, &got);
      if (!got) break;
      TRY(take_batch(r, f));
      r->busy = 1;
    }
  return 0;
}

/* ---- the bench ---- */
void v4_empty(fnx_v4 *v, struct cycle *s) {
  s->missing = v->nto_host;
  s->word = 0;
  memset(s->has, 0, v->nto_host);
  memset(s->val, 0, 4 * v->p.out.words32);
}
static int deliver(struct run *r) {
  fnx_v4 *v = r->v;
  while (r->delivered < r->end) {
    struct cycle *s = &v->slot[r->delivered % SLOTS], *far;
    if (v->nto_host ? s->missing : r->least <= r->delivered) break;
    if (!r->c->held && r->asked <= r->delivered) break;                 /* an output may leave before the FPGA has read the inputs of its cycle */
    if (r->c->outputs(r->c->n, r->c->j0 + r->delivered, s->val, s->word)) return v4_fail(v, FNXRT_EBACKEND, "the bench refuses the outputs of cycle %llu",
                                                                                       (unsigned long long)(r->c->j0 + r->delivered));
    v4_empty(v, s);
    far = &v->slot[(r->delivered + AHEAD) % SLOTS];                     /* this cycle is now near enough */
    for (uint32_t i = 0; i < v->nto_host; i++)
      if (far->has[i] == 2) {
        far->has[i] = 1;
        TRY(give_back(v, v->to_host[i]));
      }
    r->delivered++;
    r->busy = 1;
    r->moved = v->port.now(v->port.x);
  }
  return 0;
}

/* ---- inputs ---- */
static int send_one(struct run *r, uint32_t batch, int *gone) {
  fnx_v4 *v = r->v;
  const struct batch *b = &v->p.b[batch];
  *gone = 0;
  if (v->flying[batch] >= v->p.Q) return 0;
  v->b.lot = (uint16_t)b->there;
  v->b.run = v->run;
  v->b.k = (uint32_t)(r->c->j0 + r->asked - 1);
  v->b.lines = b->rows;
  memset(v->b.d, 0, 64 * (size_t)b->rows);
  for (uint32_t i = 0; i < b->n; i++) v->b.d[i] = (uint16_t)(v->group[v->p.in.x[b->e[i].name].off + b->e[i].word / 2] >> 16 * (b->e[i].word % 2));
  PORT(send, b->to, &v->b, gone);
  if (!*gone) return 0;
  v->flying[batch]++;
  r->busy = 1;
  return 0;
}
/* a group leaves whole before the next one is asked for; inside a group nobody waits for the others */
static int send_inputs(struct run *r) {
  fnx_v4 *v = r->v;
  uint32_t *b = v->from_host;
  for (;;) {
    if (r->asked > r->end) r->unsent = 0;                               /* of a cycle that will not be */
    for (uint32_t i = 0; i < r->unsent;) {
      int gone = 0;
      TRY(send_one(r, b[i], &gone));
      if (gone) {
        uint32_t x = b[i];
        b[i] = b[--r->unsent];
        b[r->unsent] = x;
      } else i++;
    }
    if (r->unsent || r->c->held || r->asked >= r->end || r->asked >= r->delivered + GROUPS || (r->c->reactive && r->asked > r->delivered)) return 0;
    if (r->c->group(r->c->n, r->c->j0 + r->asked, v->group)) return v4_fail(v, FNXRT_EBACKEND, "the bench refuses to give the inputs");
    r->asked++;
    r->unsent = v->nfrom_host;
    r->busy = 1;
    r->moved = v->port.now(v->port.x);
  }
}

/* ---- when there is nothing else to do: the registers ---- */
static int too_long(struct run *r) {
  static const char state[] = "sprd";           /* stopped, preparing, running, draining */
  fnx_v4 *v = r->v;
  char t[FNX_TEXT] = "";
  size_t n = 0;
  for (uint32_t f = 0; f < v->p.F && n < sizeof t; f++) n += (size_t)snprintf(t + n, sizeof t - n, " %c/%u/%u", state[r->seen[f][0] & 3], r->seen[f][1], r->seen[f][2]);
  return v4_fail(v, FNXRT_ETIMEOUT, "nothing moves, no error; state/j/t:%s", t);
}
static int look(struct run *r) {
  fnx_v4 *v = r->v;
  const uint64_t now = v->port.now(v->port.x);
  int change = 0, stopped = 1;
  uint32_t least = UINT32_MAX;
  if (now - r->polled < v->o.poll_ns) return v->port.relax(v->port.x), 0;
  /* reading the registers of 8 FPGAs takes as long as a cycle, and nobody empties the rings meanwhile: not at the first silence, unless only the
     registers can say what is missing */
  if (v->nto_host && r->delivered < r->end && now - r->moved < QUIET * (uint64_t)v->o.poll_ns) return v->port.relax(v->port.x), 0;
  for (uint32_t f = 0; f < v->p.F; f++) {
    uint64_t x[3] = {0};
    uint32_t done;
    TRY(get(v, f, V4_R_J, &x[1]));              /* j first: a state "stopped" read before j could be the one from before the start */
    TRY(get(v, f, V4_R_STATE, &x[0]));
    TRY(get(v, f, V4_R_CYCLE, &x[2]));
    for (int i = 0; i < 3; i++) {
      if (r->seen[f][i] != (uint32_t)x[i]) change = 1;
      r->seen[f][i] = (uint32_t)x[i];
    }
    done = (uint32_t)x[1] - (uint32_t)r->c->j0;
    if (done > r->end) {
      TRY(v4_errors(v));
      return v4_fail(v, FNXRT_EMACHINE, "FPGA %u is at cycle %u, the run ends at %u", f, (uint32_t)x[1], (uint32_t)(r->c->j0 + r->end));
    }
    if (done < least) least = done;
    if (done != r->end || x[0] != V4_STOPPED) stopped = 0;
  }
  TRY(v4_errors(v));
  r->polled = v->port.now(v->port.x);
  r->least = least;
  r->stopped = stopped;
  if (change) {
    r->moved = r->polled;
    r->late = 0;
  } else if (r->polled - r->moved > v->o.wait_ns) {
    if (r->late) return too_long(r);
    /* it may be this process that has been still, and what it does now, credits first, is what the FPGAs were waiting for: all the time again */
    r->late = 1;
    r->moved = r->polled;
  }
  return 0;
}

static int all_of_it(struct run *r) {
  fnx_v4 *v = r->v;
  const uint32_t F = v->p.F;
  if (r->c->j0 != v->j || !r->c->N) return v4_fail(v, FNXRT_EBACKEND, "a run of %u cycles from %llu, the machine is at %llu", r->c->N,
                                                   (unsigned long long)r->c->j0, (unsigned long long)v->j);
  if (r->c->mask && !v->p.has_stop) return v4_fail(v, FNXRT_EBACKEND, "a run that stops at a condition: no batch of the program carries them");       /* ISA §2.6 */
  v->run++;
  for (uint32_t f = 0; f < F; f++) {
    TRY(set(v, f, V4_R_N, r->c->N));
    TRY(set(v, f, V4_R_MASK, r->c->mask));
    TRY(set(v, f, V4_R_HELD, r->c->held != 0));
  }
  for (uint32_t f = 0; f < F; f++) TRY(set(v, f, V4_R_START, v->run));
  r->moved = v->port.now(v->port.x);
  r->polled = r->moved - v->o.poll_ns;
  for (;;) {
    r->busy = 0;
    TRY(take_batches(r));
    TRY(take_credits(v, &r->busy));
    TRY(deliver(r));
    TRY(send_inputs(r));
    TRY(v->port.flush(v->port.x, v->err));
    if (r->busy) {
      r->moved = v->port.now(v->port.x);
      r->late = 0;
      continue;
    }
    r->stopped = 0;
    TRY(look(r));
    if (r->stopped && r->delivered == r->end) return 0;
  }
}

int v4_run(void *x, const fnx_run *c, uint32_t *done, char *err) {
  fnx_v4 *v = x;
  struct run r = {.v = v, .c = c, .end = c->N};
  int e;
  v->err = err;
  e = all_of_it(&r);
  *done = (uint32_t)r.delivered;
  if (e) v->clean = 0;
  else v->j += r.delivered;
  return e;
}

/* ---- between two programs ---- */
/* the copies that an FPGA has sent and whose credit has not come back */
static int nothing_leaves(fnx_v4 *v, int *nothing) {
  *nothing = 1;
  for (uint32_t i = 0; i < v->p.nb; i++) if (v->flying[i]) return *nothing = 0;
  for (uint32_t f = 0; f < v->p.F; f++)
    for (uint32_t i = 0; i < v->t[f].nout; i++) {
      uint64_t n = 0;
      PORT(read, f, V4_MACHINE(V4_Z_DEPARTURES, 2 * i), &n, 1);
      if (n) return *nothing = 0;
    }
  return 0;
}
int v4_drain(fnx_v4 *v) {
  uint64_t since = v->port.now(v->port.x);
  for (;;) {
    int some = 0, nothing;
    for (uint32_t f = 0; f < v->p.F; f++) {
      PORT(receive, f, &v->b, &some);
      if (some) return v4_fail(v, FNXRT_EMACHINE, "FPGA %u sends batch %u with the engine stopped", f, v->b.lot);
    }
    TRY(take_credits(v, &some));
    TRY(v->port.flush(v->port.x, v->err));
    TRY(nothing_leaves(v, &nothing));
    if (nothing) return v4_errors(v);
    if (some) since = v->port.now(v->port.x);
    else if (v->port.now(v->port.x) - since > v->o.wait_ns) {
      TRY(v4_errors(v));
      return v4_fail(v, FNXRT_ETIMEOUT, "some batches never end their journey");
    }
    v->port.relax(v->port.x);
  }
}
