/* See replay.h. */
#include "replay.h"

#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define ARRIVED 0x80000000u
#define NUMBERS 65536

/* ------------------------------------------------------------------ the recording */
static int complain(char *error, size_t size, const char *format, ...) __attribute__((format(printf, 3, 4)));
static int complain(char *error, size_t size, const char *format, ...) {
  va_list v;
  va_start(v, format);
  vsnprintf(error, size, format, v);
  va_end(v);
  return -1;
}

static int participant(int32_t v, uint32_t fpgas) { return v >= -1 && v < (int32_t)fpgas; }

static int check(const struct recording *r, char *error, size_t size) {
  const struct rec_header *h = &r->h;
  for (uint32_t i = 0; i < h->lots; i++) {
    const struct rec_lot *l = &r->lot[i];
    if (!participant(l->from, h->fpgas) || !participant(l->to, h->fpgas) || l->entries < 1 || l->entries > FNXS_MAX_LINES * 32 ||
        (l->to >= 0 && (l->at_receiver < 0 || l->at_receiver >= NUMBERS)) || (l->from >= 0 && (l->at_sender < 0 || l->at_sender >= NUMBERS)))
      return complain(error, size, "lot %u of the recording is not possible", i);
  }
  for (uint32_t i = 0; i < h->messages; i++) {
    const struct rec_message *m = &r->message[i];
    if (m->lot >= h->lots || m->k >= 0x1000000u || m->word > h->words || h->words - m->word < (uint32_t)r->lot[m->lot].entries)
      return complain(error, size, "message %u of the recording is not possible", i);
  }
  return 0;
}

int recording_load(struct recording *r, const char *path, char *error, size_t size) {
  memset(r, 0, sizeof *r);
  FILE *f = fopen(path, "rb");
  if (!f) return complain(error, size, "cannot open %s", path);
  int bad = fread(&r->h, sizeof r->h, 1, f) != 1 || r->h.magic != RECORDING_MAGIC || r->h.version != RECORDING_VERSION || r->h.fpgas < 1 || r->h.fpgas > 8 ||
            r->h.copies < 1 || r->h.copies > 64 || r->h.lots < 1 || r->h.lots > NUMBERS || r->h.messages < 1 || r->h.messages >= ARRIVED || r->h.words < 1;
  if (!bad) {
    size_t a = r->h.lots * sizeof *r->lot, b = r->h.messages * sizeof *r->message, c = r->h.words * sizeof *r->word;
    r->bytes = a + b + c;
    long start = ftell(f);
    bad = fseek(f, 0, SEEK_END) != 0 || (uint64_t)ftell(f) != (uint64_t)start + r->bytes || fseek(f, start, SEEK_SET) != 0;          /* before believing the sizes */
    if (!bad) {
      r->lot = (struct rec_lot *)malloc(a); r->message = (struct rec_message *)malloc(b); r->word = (uint16_t *)malloc(c);
      bad = !r->lot || !r->message || !r->word || fread(r->lot, a, 1, f) != 1 || fread(r->message, b, 1, f) != 1 || fread(r->word, c, 1, f) != 1;
    }
  }
  fclose(f);
  if (bad) (void)complain(error, size, "%s is not a whole recording", path);
  else bad = check(r, error, size) != 0;
  if (bad) { recording_free(r); return -1; }
  return 0;
}

int recording_save(const struct recording *r, const char *path) {
  FILE *f = fopen(path, "wb");
  if (!f) return -1;
  int ok = fwrite(&r->h, sizeof r->h, 1, f) == 1 && fwrite(r->lot, sizeof *r->lot, r->h.lots, f) == r->h.lots &&
           fwrite(r->message, sizeof *r->message, r->h.messages, f) == r->h.messages && fwrite(r->word, sizeof *r->word, r->h.words, f) == r->h.words;
  return fclose(f) == 0 && ok ? 0 : -1;
}

void recording_free(struct recording *r) {
  free(r->lot); free(r->message); free(r->word);
  r->lot = NULL; r->message = NULL; r->word = NULL;
}

/* ------------------------------------------------------------------ one round */
static int wrong(struct replay *r, const char *format, ...) __attribute__((format(printf, 2, 3)));
static int wrong(struct replay *r, const char *format, ...) {
  va_list v;
  va_start(v, format);
  vsnprintf(r->error, sizeof r->error, format, v);
  va_end(v);
  return -1;
}
static int index_of(int32_t p) { return p < 0 ? FNXS_HOST : p; }               /* the host is -1 in the table of the lots, 8 here */
static const char *name(int p, char *s) { if (p == FNXS_HOST) strcpy(s, "the host"); else snprintf(s, 16, "FPGA %d", p); return s; }

void replay_close(struct replay *r) {
  for (int p = 0; p < 9; p++) { free(r->todo[p]); free(r->want[p]); free(r->have[p]); r->todo[p] = r->want[p] = r->have[p] = NULL; }
  free(r->expected); free(r->kept); free(r->in_flight); free(r->for_fpga); free(r->from_fpga);
  r->expected = r->kept = NULL; r->in_flight = r->for_fpga = r->from_fpga = NULL;
}

static int index_lots(struct replay *r) {
  for (long i = 0; i < 9l * NUMBERS; i++) r->for_fpga[i] = r->from_fpga[i] = -1;
  for (uint32_t i = 0; i < r->rec->h.lots; i++) {
    const struct rec_lot *l = &r->rec->lot[i];
    int from = index_of(l->from), to = index_of(l->to);
    /* the host knows a lot by its number in the whole table */
    int *seat = from == r->real && to != r->real ? &r->for_fpga[to * NUMBERS + (l->to < 0 ? (int)i : l->at_receiver)]
              : to == r->real && from != r->real ? &r->from_fpga[from * NUMBERS + (l->from < 0 ? (int)i : l->at_sender)] : NULL;
    if (!seat) continue;
    if (*seat >= 0) return wrong(r, "lots %d and %u of the recording have the same number", *seat, i);
    *seat = (int)i;
  }
  return 0;
}

enum { STOP_LOT = 2 };                         /* rec_lot.type: 0 state, 1 input, 2 stop, 3 output */

int replay_open(struct replay *r, const struct recording *rec, struct peers *peers, struct fnxs_host *host, int real) {
  uint32_t lots = rec->h.lots;
  memset(r, 0, sizeof *r);
  r->rec = rec; r->peers = peers; r->host = host; r->real = real;
  if ((int)rec->h.fpgas != host->n || real < 0 || real >= host->n) return wrong(r, "the recording is of %u FPGAs, the exchange has %d, the real one is %d", rec->h.fpgas, host->n, real);
  for (uint32_t i = 0; i < rec->h.messages; i++) if (rec->message[i].k >= r->vcycles) r->vcycles = rec->message[i].k + 1;
  for (int p = 0; p < 9; p++) {
    r->todo[p] = (uint32_t *)calloc(rec->h.messages, sizeof(uint32_t));
    r->want[p] = (uint32_t *)calloc(r->vcycles, sizeof(uint32_t));
    r->have[p] = (uint32_t *)calloc(r->vcycles, sizeof(uint32_t));
  }
  r->expected = (uint32_t *)calloc((size_t)r->vcycles * lots, sizeof(uint32_t));
  r->in_flight = (int *)calloc(lots, sizeof(int));
  r->kept = (uint32_t *)calloc((size_t)lots * rec->h.copies, sizeof(uint32_t));
  r->for_fpga = (int *)malloc(9 * NUMBERS * sizeof(int));
  r->from_fpga = (int *)malloc(9 * NUMBERS * sizeof(int));
  int ok = r->expected && r->in_flight && r->kept && r->for_fpga && r->from_fpga;
  for (int p = 0; p < 9; p++) ok = ok && r->todo[p] && r->want[p] && r->have[p];
  if (!ok) { replay_close(r); return wrong(r, "no memory"); }
  if (index_lots(r)) { replay_close(r); return -1; }
  for (uint32_t i = 0; i < rec->h.messages; i++) {
    const struct rec_message *m = &rec->message[i];
    int from = index_of(rec->lot[m->lot].from), to = index_of(rec->lot[m->lot].to);
    if (from == to || (from != real && to != real)) continue;
    if (to == real) { r->todo[from][r->todo_n[from]++] = i; continue; }
    uint32_t *seat = &r->expected[(size_t)m->k * lots + m->lot];
    if (*seat) { replay_close(r); return wrong(r, "lot %u is there twice in Vcycle %u of the recording", m->lot, m->k); }
    *seat = i + 1;
    r->want[to][m->k]++;
    if (rec->lot[m->lot].type == STOP_LOT) r->stopped_by[to] = 1;
  }
  return 0;
}

/* moves on over the Vcycles of which p has every lot (of some it gets none) */
static void count_whole(struct replay *r, int p) { while (r->whole[p] < r->vcycles && r->have[p][r->whole[p]] == r->want[p][r->whole[p]]) r->whole[p]++; }

void replay_begin(struct replay *r, uint16_t run) {
  r->run = run;
  if (r->session != r->host->session) {        /* off and on again since the last round: no bell has been rung, no lot is on its way */
    r->session = r->host->session;
    memset(r->rung, 0, sizeof r->rung);
    memset(r->in_flight, 0, r->rec->h.lots * sizeof(int));
    memset(r->moved, 0, sizeof r->moved);
  }
  if (r->wrong_credits == 2 && r->peers->fpga[r->teller].fault.only_credits) r->peers->fpga[r->teller].fault = (struct peer_fault){0};           /* it has sent none */
  r->keeper = r->late = r->teller = -1; r->kept_n = 0; r->last_moment = r->wrong_credits = 0;
  for (int p = 0; p < 9; p++) { r->next[p] = r->whole[p] = r->stops[p] = 0; memset(r->have[p], 0, r->vcycles * sizeof(uint32_t)); count_whole(r, p); }
  for (size_t i = 0; i < (size_t)r->vcycles * r->rec->h.lots; i++) r->expected[i] &= ~ARRIVED;
}

/* how many copies of lot i are at p with their credit still here: kept, or in the queue of what p gives back */
static uint32_t still_here(const struct replay *r, int p, uint32_t i) {
  uint16_t number = (uint16_t)r->rec->lot[i].at_sender;
  uint32_t n = 0;
  for (uint32_t j = 0; j < r->kept_n; j++) n += r->kept[j] == i;
  if (p == FNXS_HOST) for (uint32_t j = r->host->f[r->real].rr; j != r->host->f[r->real].rw; j++) n += r->host->f[r->real].give_back[j % FNXS_CREDIT_QUEUE] == number;
  else for (uint32_t j = r->peers->fpga[p].way[r->real].give_r; j != r->peers->fpga[p].way[r->real].give_w; j++) n += r->peers->fpga[p].way[r->real].give[j % PEERS_CREDITS] == number;
  return n;
}
static int give_back(struct replay *r, int p, uint32_t i) {
  char s[16];
  uint16_t number = (uint16_t)r->rec->lot[i].at_sender;
  return (p == FNXS_HOST ? fnxs_give_back(r->host, r->real, number) : peers_give_back(r->peers, p, r->real, number)) ? 0 : wrong(r, "%s has too many credits to give back", name(p, s));
}

/* a lot of the real FPGA has arrived at p: is it the one of the recording? */
static int arrived(struct replay *r, int p, const struct fnxs_lot *l) {
  char s[16];
  int i = r->for_fpga[p * NUMBERS + l->lot];
  if (i < 0) return wrong(r, "%s got lot %u, which is not one of its own", name(p, s), l->lot);
  const struct rec_lot *t = &r->rec->lot[i];
  if (l->run != r->run) return wrong(r, "lot %d for %s has run %u, not %u", i, name(p, s), l->run, r->run);
  uint32_t *seat = l->k < r->vcycles ? &r->expected[(size_t)l->k * r->rec->h.lots + (size_t)i] : NULL;
  if (!seat || !*seat) return wrong(r, "lot %d for %s, Vcycle %u: not in the recording", i, name(p, s), l->k);
  if (*seat & ARRIVED) return wrong(r, "lot %d for %s, Vcycle %u: arrived twice", i, name(p, s), l->k);
  for (uint32_t k = l->k; k-- > 0;) {          /* the copies of a lot arrive in the order of the Vcycles (contract §4, rule 1) */
    uint32_t before = r->expected[(size_t)k * r->rec->h.lots + (size_t)i];
    if (before && !(before & ARRIVED)) return wrong(r, "lot %d for %s, Vcycle %u: arrived before that of Vcycle %u", i, name(p, s), l->k, k);
    if (before) break;
  }
  if (l->lines != (unsigned)(t->entries + 31) / 32) return wrong(r, "lot %d for %s, Vcycle %u: %u lines", i, name(p, s), l->k, l->lines);
  const uint16_t *w = r->rec->word + r->rec->message[*seat - 1].word;
  for (int j = 0; j < t->entries; j++) {       /* after the last entry a lot has no value that counts (contract §2) */
    uint16_t v;
    memcpy(&v, l->d + 2 * (size_t)j, 2);
    if (v != w[j]) return wrong(r, "lot %d for %s, Vcycle %u, word %d: 0x%04x, the recording has 0x%04x", i, name(p, s), l->k, j, v, w[j]);
  }
  /* a credit that has not left cannot have been used: with this one, no more copies than the program allows (contract §2, `cr`) */
  uint32_t copies = still_here(r, p, (uint32_t)i) + 1;
  if (copies > r->rec->h.copies) return wrong(r, "lot %d for %s, Vcycle %u: %u copies without a credit, %u allowed", i, name(p, s), l->k, copies, r->rec->h.copies);
  *seat |= ARRIVED;
  r->have[p][l->k]++;
  r->moved[p][1] += 1 + l->lines;
  r->stops[p] += t->type == STOP_LOT;
  count_whole(r, p);
  r->lots_checked++; r->words_checked += (uint64_t)t->entries;
  if (p != r->keeper) return give_back(r, p, (uint32_t)i);
  r->kept[r->kept_n++] = (uint32_t)i;          /* there is room: at most `copies` of each lot */
  return 0;
}

static int credit(struct replay *r, int p, uint16_t number) {
  char s[16];
  int i = r->from_fpga[p * NUMBERS + number];
  if (i < 0) return wrong(r, "%s got a credit for lot %u, which it does not send", name(p, s), number);
  if (--r->in_flight[i] < 0) return wrong(r, "%s got one credit too many for lot %d", name(p, s), i);
  return 0;
}

/* could an FPGA be sending its lots of Vcycle k, with what it has had from the real one? In the period k it may still wait for the state of k - 1; the
 * stop lot of k - 1 it has used at the end of the period before (ISA v4 §5.2). They arrive in order */
static int may_be_at(const struct replay *r, int p, uint32_t k) { return r->whole[p] + 1 >= k && (!r->stopped_by[p] || r->stops[p] >= k); }
/* must it send them now? The real one has sent all of its own of k, and goes no further: without these it cannot end k (stop), nor go on in k + 1 (state) */
static int last_moment(const struct replay *r, uint32_t k) {
  for (int p = 0; p < 9; p++) if (r->whole[p] <= k && r->whole[p] < r->vcycles) return 0;
  return 1;
}

/* sends as many messages as it can; how many, or -1 */
static int send_some(struct replay *r, int p) {
  uint8_t d[FNXS_MAX_LINES * 64];
  int sent = 0;
  if (p == r->teller && r->wrong_credits == 1 && r->next[p] >= r->wrong_at) {
    r->peers->fpga[p].fault = (struct peer_fault){.kind = r->wrong_kind, .to = r->real, .repair_after = UINT32_MAX, .only_credits = 1, .flip = r->wrong_bit};
    r->wrong_credits = 2;
  }
  for (; r->next[p] < r->todo_n[p]; r->next[p]++, sent++) {
    const struct rec_message *m = &r->rec->message[r->todo[p][r->next[p]]];
    const struct rec_lot *t = &r->rec->lot[m->lot];
    unsigned lines = (unsigned)(t->entries + 31) / 32;
    uint16_t number = (uint16_t)t->at_receiver, run = (uint16_t)(r->run + r->run_offset);
    if (p == r->late && r->next[p] >= r->late_at) break;
    if (p != FNXS_HOST && (!may_be_at(r, p, m->k) || (r->last_moment && !last_moment(r, m->k)))) break;
    if (r->in_flight[m->lot] >= (int)r->rec->h.copies) break;
    memset(d + 64 * (size_t)(lines - 1), 0xAD, 64);
    memcpy(d, r->rec->word + m->word, 2 * (size_t)t->entries);
    int wrong_one = p == r->teller && !r->wrong_credits && r->next[p] == r->wrong_at;
    if (wrong_one) r->peers->fpga[p].fault = (struct peer_fault){.kind = r->wrong_kind, .to = r->real, .repair_after = UINT32_MAX, .flip = r->wrong_bit};
    int gone = p == FNXS_HOST ? fnxs_send(r->host, r->real, number, run, m->k, lines, d) : peers_send(r->peers, p, r->real, number, run, m->k, lines, d);
    if (gone < 0) return wrong(r, "a lot of the recording cannot be sent: is the exchange on?");
    if (!gone) { if (wrong_one) r->peers->fpga[p].fault.kind = PEERS_GOOD; break; }
    r->in_flight[m->lot]++;
    r->moved[p][0] += 1 + lines;
    r->lots_sent++;
  }
  return sent;
}

/* p has seen the bell of a message of the real one that it has not been able to read */
static int unread(const struct replay *r, int p) {
  if (p == FNXS_HOST) return r->host->f[r->real].peer_tail != r->host->f[r->real].head;
  return r->peers->fpga[p].way[r->real].seen != r->peers->fpga[p].way[r->real].head;
}
static int quiet(const struct replay *r, int p) { return p == FNXS_HOST ? fnxs_idle(r->host) : peers_idle(r->peers, p); }

/* The bells for p at place q: the value that who writes there has rung last, or 0 before the first time. Only the real one writes behind our back */
static int bells_untouched(struct replay *r) {
  char s[16];
  const struct fnxs_host *h = r->host;
  for (int p = 0; p < 9; p++) {
    if (p != FNXS_HOST && p >= h->n) continue;
    const uint64_t *bells = (const uint64_t *)(const void *)(h->virt[p] + fnxs_bell_offset(h->a));
    for (int q = 0; q < 8; q++) {
      int by_host = p == q;                    /* the host sits in the place of the reader */
      if (q == r->real && !by_host) continue;  /* its own place */
      uint64_t v = __atomic_load_n(bells + q, __ATOMIC_ACQUIRE), right = 0;
      if (by_host) right = h->f[p].tail | (uint64_t)h->f[p].told << 24 | (uint64_t)h->session << 48;
      else if (q < h->n) right = r->peers->fpga[q].way[p].tail | (uint64_t)r->peers->fpga[q].way[p].told << 24 | (uint64_t)h->session << 48;
      if (v == right && v) r->rung[p][q] = 1;
      else if (v || r->rung[p][q]) return wrong(r, "the real FPGA has written over a bell that is not its own: for %s, place %d, 0x%016llx", name(p, s), q, (unsigned long long)v);
    }
  }
  return 0;
}

/* nobody writes in the rings between two fakes, nor in those between a fake and the host, nor in those of the FPGAs that are not there. Not seen: a line
 * written again in a ring that the real one reads, where the fakes and the host write; if it has not read it yet, its CRC is wrong */
static int rings_untouched(struct replay *r) {
  char s[16];
  const struct fnxs_host *h = r->host;
  for (int p = 0; p < 9; p++) {
    if (p != FNXS_HOST && p >= h->n) continue;
    for (int q = p == r->real ? h->n : 0; q < 8; q++) {
      const uint64_t *ring = (const uint64_t *)(const void *)(h->virt[p] + fnxs_ring_offset(h->a, q));
      for (size_t i = 0; q != r->real && i < fnxs_ring_bytes(h->a) / 8; i++)
        if (ring[i]) return wrong(r, "the real FPGA has written in a ring that is not its own: for %s, place %d, line %zu", name(p, s), q, i / 8);
    }
  }
  return 0;
}

int replay_step(struct replay *r) {
  static _Thread_local struct fnxs_lot l;
  int done = r->kept_n == 0;
  for (int p = 0; p < 9; p++) {
    uint16_t number;
    if (p == r->real || (p != FNXS_HOST && p >= r->host->n)) continue;
    if (r->turn[p]++ >= r->slow[p]) {
      r->turn[p] = 0;
      while (p == FNXS_HOST ? fnxs_receive(r->host, r->real, &l) : peers_receive(r->peers, p, r->real, &l)) if (arrived(r, p, &l)) return -1;
      while (p == FNXS_HOST ? fnxs_take_credit(r->host, r->real, &number) : peers_take_credit(r->peers, p, r->real, &number)) if (credit(r, p, number)) return -1;
      if (send_some(r, p) < 0) return -1;
      if (p == FNXS_HOST) fnxs_flush(r->host); else peers_flush(r->peers, p);
    }
    done = done && r->next[p] == r->todo_n[p] && r->whole[p] == r->vcycles && quiet(r, p);
  }
  if (bells_untouched(r)) return -1;
  if (r->host->error) return wrong(r, "error %u of the host part (fnxs_host.h)", r->host->error);
  for (int p = 0; p < r->host->n; p++) {       /* a fake sees what no lot shows: a bell of the real FPGA that cannot be */
    uint32_t e = p == r->real ? 0 : peers_read(r->peers, p, FNXS_R_ERRORS);
    if (e) return wrong(r, "FPGA %d, a fake one, has errors 0x%x in register 4 (contract, 5)", p, e);
    if (p != r->real && r->peers->fpga[p].odd) return wrong(r, "FPGA %d, a fake one, got a header that is not 0 where it should be (contract, 2)", p);
  }
  for (uint32_t i = 0; done && i < r->rec->h.lots; i++) done = r->in_flight[i] == 0;
  return done;
}

void replay_waiting(const struct replay *r, char *text, size_t size) {
  size_t n = 0;
  text[0] = 0;
  for (int p = 0; p < 9 && n < size; p++) {
    char s[16];
    if (p == r->real || (p != FNXS_HOST && p >= r->host->n)) continue;
    if (r->whole[p] < r->vcycles)
      n += (size_t)snprintf(text + n, size - n, "%s waits for %u of %u lots of Vcycle %u; ", name(p, s), r->want[p][r->whole[p]] - r->have[p][r->whole[p]], r->want[p][r->whole[p]], r->whole[p]);
    if (n < size && r->next[p] < r->todo_n[p]) {
      const struct rec_message *m = &r->rec->message[r->todo[p][r->next[p]]];
      if (r->in_flight[m->lot] >= (int)r->rec->h.copies) n += (size_t)snprintf(text + n, size - n, "%s waits for a credit for lot %u (Vcycle %u); ", name(p, s), m->lot, m->k);
    }
  }
  int flying = 0;
  for (uint32_t i = 0; i < r->rec->h.lots; i++) flying += r->in_flight[i];
  if (n < size) snprintf(text + n, size - n, "%d credits of the real FPGA not back", flying);
}

uint64_t replay_rereads(const struct replay *r) {
  uint64_t n = r->host->rereads;
  for (int p = 0; p < r->host->n; p++) if (p != r->real) n += peers_read(r->peers, p, 22);
  return n;
}

/* ------------------------------------------------------------------ many rounds */
static int tick(struct replay *r, const struct replay_board *b, uint64_t *now) { return (*now = b->now_us(b->ctx)) == ~0ull ? wrong(r, "the board has failed") : 0; }

static uint32_t gets(const struct replay *r, int p) { uint32_t n = 0; for (uint32_t k = 0; k < r->vcycles; k++) n += r->want[p][k]; return n; }
static uint32_t sends(const struct replay *r, int p) { return r->todo_n[p]; }
static uint32_t fake_sends(const struct replay *r, int p) { return p == FNXS_HOST ? 0 : r->todo_n[p]; }

/* the next participant, in turn, that has something to do with the real one; -1: none */
static int next_one(const struct replay *r, int *turn, uint32_t (*does)(const struct replay *, int)) {
  for (int i = 0; i < 9; i++) {
    int p = *turn;
    *turn = (p + 1) % 9;
    if (does(r, p)) return p;
  }
  return -1;
}

/* number of the first message from p of Vcycle k or after */
static uint32_t first_from(const struct replay *r, int p, uint32_t k) {
  uint32_t i = 0;
  while (i < r->todo_n[p] && r->rec->message[r->todo[p][i]].k < k) i++;
  return i;
}

/* who keeps its credits in this trial; who stops sending, and from which lot of which Vcycle: half of them, or its last one; who sends a wrong message, a third
 * of the way. The wrong one not in the rounds with lots before the start, where it would stay wrong for too long */
static void choose_trial(struct replay *r, uint32_t trial) {
  static const int kinds[3] = {PEERS_BAD_CRC, PEERS_OLD_SESSION, PEERS_OLD_PLACE};
  static const unsigned bits[4] = {13, 34, 28, 5};                             /* of the CRC; of the last line; of the CRC; of the CRC of a message of credits alone */
  if (!trial) { r->next_keeper = r->next_late = r->next_teller = 0; (void)next_one(r, &r->next_keeper, gets); }                   /* one ahead of the late one */
  r->keeper = next_one(r, &r->next_keeper, gets);                              /* each of the two goes round all of its own, whatever the other does */
  r->late = next_one(r, &r->next_late, sends);
  r->last_moment = trial % 3 == 0;
  if (trial < REPLAY_TRIALS && trial % 2 == 0) r->teller = next_one(r, &r->next_teller, fake_sends);
  if (r->teller >= 0) {
    r->wrong_kind = kinds[trial / 2 % 3];
    r->wrong_bit = bits[trial / 6 % 4];
    r->wrong_credits = trial / 6 % 4 == 3;
    r->wrong_at = first_from(r, r->teller, r->vcycles / 3);
    if (r->wrong_at == r->todo_n[r->teller]) r->wrong_at = 0;
  }
  if (r->late < 0) return;
  uint32_t last = r->rec->message[r->todo[r->late][r->todo_n[r->late] - 1]].k;
  uint32_t k = trial / 9 % 2 ? last : r->vcycles / 2 < last ? r->vcycles / 2 : last;
  uint32_t first = first_from(r, r->late, k), after = first_from(r, r->late, k + 1);
  r->late_at = first + (after > first ? trial / 2 % (after - first) : 0);      /* also between two lots of a Vcycle: a stop lot may be late alone */
}

/* the first lots go to a machine that has not started yet: it must keep them */
static int before_the_start(struct replay *r, const struct replay_board *b) {
  uint64_t start, now;
  if (tick(r, b, &start)) return -1;
  now = start;
  for (int i = 0; i < REPLAY_KEEP_LOOPS || now - start < REPLAY_KEEP_US; i++) if (replay_step(r) < 0 || tick(r, b, &now)) return -1;
  return 0;
}

/* one round, from start to the last credit: 0 right, -1 see error */
static int play(struct replay *r, const struct replay_board *b, uint64_t stall_us) {
  char who[300];
  uint64_t moved, now, before = ~0ull;
  uint32_t loops = 0;
  if (tick(r, b, &moved)) return -1;
  for (int s; (s = replay_step(r)) != 1;) {
    if (s < 0 || tick(r, b, &now)) return -1;
    uint64_t sum = r->lots_sent + r->lots_checked;
    for (uint32_t i = 0; i < r->rec->h.lots; i++) sum += (uint64_t)r->in_flight[i] << 40;                  /* a credit that comes back is a move too */
    if (sum != before) { before = sum; moved = now; loops = 0; }
    else if (++loops >= REPLAY_KEEP_LOOPS && now - moved >= REPLAY_WRONG_US && r->teller >= 0 && r->peers->fpga[r->teller].repair.wait) {
      if (peers_repair(r->peers, r->teller)) return wrong(r, "the real FPGA has taken a message of FPGA %d that is not right (%s)", r->teller, r->wrong_kind == PEERS_BAD_CRC ? "CRC" : r->wrong_kind == PEERS_OLD_SESSION ? "session" : "position");
      moved = now; loops = 0;
    }
    else if (loops >= REPLAY_KEEP_LOOPS && now - moved >= REPLAY_KEEP_US && (r->kept_n || r->late >= 0)) {                /* it has waited: a right one goes on now */
      int p = r->keeper;
      if (!r->kept_n) r->late = -1;
      else r->keeper = -1;
      while (r->kept_n) if (give_back(r, p, r->kept[--r->kept_n])) return -1;
      moved = now; loops = 0;
    }
    else if (now - moved > stall_us) { replay_waiting(r, who, sizeof who); return wrong(r, "nothing moves: %s", who); }
  }
  return 0;
}

/* After the last round nobody would see one lot too many, nor a message that cannot be read: look a little longer. */
static int look_longer(struct replay *r, const struct replay_board *b, uint64_t stall_us) {
  uint64_t start, now;
  int who = 0;
  if (tick(r, b, &start)) return -1;
  do {
    if (replay_step(r) < 0 || tick(r, b, &now)) return -1;
    for (who = 0; who < 9 && (who == r->real || (who != FNXS_HOST && who >= r->host->n) || !unread(r, who)); who++) {}
  } while (now - start < REPLAY_QUIET_US || (who < 9 && now - start < stall_us));
  char s[16];
  return who < 9 ? wrong(r, "%s cannot read a message that the real one has sent", name(who, s)) : 0;
}

uint64_t replay_positions(const struct replay *r) {
  uint64_t least = ~0ull;
  for (int p = 0; p < 9; p++) {
    if (sends(r, p) && r->moved[p][0] < least) least = r->moved[p][0];
    if (gets(r, p) && r->moved[p][1] < least) least = r->moved[p][1];
  }
  return least == ~0ull ? 0 : least;
}

uint32_t replay_many(struct replay *r, const struct replay_board *b, uint32_t rounds, uint16_t first_run, uint64_t stall_us) {
  r->error[0] = 0;
  for (uint32_t round = 0; round < rounds; round++) {
    uint16_t run = (uint16_t)(first_run + round);
    char why[sizeof r->error];
    const char *step = "load";
    int s = b->load(b->ctx, run);
    if (!s) {
      replay_begin(r, run);
      if (round < REPLAY_TRIALS || round % 64 == 0) {
        choose_trial(r, round);
        if (round % 2) { step = "before the start"; s = before_the_start(r, b); }
      }
    }
    if (!s) { step = "start"; s = b->start(b->ctx, run); }
    if (!s) {
      step = "replay"; s = play(r, b, stall_us);
    }
    if (!s) { step = "check"; s = b->check(b->ctx); }
    if (!s) {
      uint32_t e = r->host->p.read(r->host->p.ctx, r->real, FNXS_R_ERRORS);
      if (e) s = wrong(r, "errors 0x%x in register 4 of the real FPGA", e);
    }
    if (!s && (round < REPLAY_TRIALS || round % 64 == 0 || round + 1 == rounds)) s = rings_untouched(r);
    if (!s && round + 1 == rounds) { step = "after the end"; s = look_longer(r, b, stall_us); }
    if (s) {
      memcpy(why, r->error, sizeof why);
      (void)wrong(r, "round %u (run %u), %s: %.340s", round, run, step, why[0] ? why : "see the board");
      return round;
    }
  }
  return rounds;
}
