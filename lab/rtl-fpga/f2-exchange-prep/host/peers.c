/* See peers.h. The sending and receiving side are written again from the contract, not taken from fnxs_host.h, which is the other end of the
 * same rings: only the CRC and the names of the registers are shared. */
#include "peers.h"

enum { COUNT_SENT = 16, COUNT_LINES, COUNT_CREDITS_ONLY, COUNT_BELLS, COUNT_RECEIVED, COUNT_LINES_IN, COUNT_REREADS, COUNT_NO_ROOM };
#define MASK24 0xFFFFFFu

void peers_init(struct peers *s) { memset(s, 0, sizeof *s); }

int peers_region(struct peers *s, uint64_t phys, uint8_t *virt, uint64_t bytes) {
  if (s->regions == (int)(sizeof s->region / sizeof *s->region)) return -1;
  s->region[s->regions].phys = phys;
  s->region[s->regions].bytes = bytes;
  s->region[s->regions++].virt = virt;
  return 0;
}

void peers_add(struct peers *s, int fpga) {
  struct peer *f = &s->fpga[fpga];
  memset(f, 0, sizeof *f);
  f->present = 1;
  f->reg[FNXS_R_ID] = FNXS_IDENTITY;
  f->reg[FNXS_R_VERSION] = 1;
  f->reg[FNXS_R_NUMBER] = 11u << 8;
  f->reg[FNXS_R_CADENCE] = 48 | 64u << 16;
}

/* ------------------------------------------------------------------ registers (contract §5) */
static int is_on(const struct peer *f) { return f->reg[FNXS_R_COMMAND] & 1; }

/* the memory at a physical address, if all of it is ours and it is aligned to its length */
static uint8_t *at(const struct peers *s, const struct peer *f, unsigned reg, uint64_t bytes) {
  uint64_t p = f->reg[reg] | (uint64_t)f->reg[reg + 1] << 32;
  if (p % bytes) return NULL;
  for (int i = 0; i < s->regions; i++)
    if (s->region[i].bytes >= bytes && p >= s->region[i].phys && p - s->region[i].phys <= s->region[i].bytes - bytes) return s->region[i].virt + (p - s->region[i].phys);
  return NULL;
}

static int active(const struct peer *f, int p) {
  return p >= 0 && p <= FNXS_HOST && p != (int)(f->reg[FNXS_R_NUMBER] & 7) && (f->reg[FNXS_R_PARTICIPANT + 8 * p + 6] & 1);
}

static void turn_on(struct peers *s, struct peer *f) {
  int a = f->reg[FNXS_R_NUMBER] >> 8 & 15, me = f->reg[FNXS_R_NUMBER] & 7;
  uint8_t *bells = at(s, f, FNXS_R_BELL, 64);
  if (a < 9 || !bells) { s->bad_address++; return; }
  memset(f->way, 0, sizeof f->way);
  for (int p = 0; p <= FNXS_HOST; p++) {
    struct peer_way *w = &f->way[p];
    unsigned r = FNXS_R_PARTICIPANT + 8 * (unsigned)p;
    if (!active(f, p)) continue;
    uint8_t *theirs = at(s, f, r + 4, 64);
    w->out = at(s, f, r, (uint64_t)64 << a);
    w->in = at(s, f, r + 2, (uint64_t)64 << a);
    if (!w->out || !w->in || !theirs) { s->bad_address++; return; }
    w->bell_out = (uint64_t *)(void *)theirs + me;                             /* FPGA i writes place i, everywhere */
    w->bell_in = (const uint64_t *)(void *)bells + (p == FNXS_HOST ? me : p);  /* the host uses the place of the reader */
    w->tail = w->freed = w->head = w->told = w->seen = s->pos0;
  }
  memset(&f->reg[COUNT_SENT], 0, 8 * sizeof *f->reg);
  f->reg[FNXS_R_ERRORS] = 0;
  f->repair.wait = 0;
  f->odd = 0;
  f->reg[FNXS_R_COMMAND] = 1;
}

uint32_t peers_read(struct peers *s, int fpga, unsigned reg) {
  const struct peer *f = &s->fpga[fpga];
  if (reg >= 128 || !f->present) return 0xFFFFFFFFu;
  if (reg == FNXS_R_STATUS) return is_on(f) ? FNXS_ON | (peers_idle(s, fpga) ? (uint32_t)FNXS_IDLE : 0u) : (uint32_t)FNXS_STOPPED;
  return f->reg[reg];
}

void peers_write(struct peers *s, int fpga, unsigned reg, uint32_t v) {
  struct peer *f = &s->fpga[fpga];
  if (reg >= 128 || !f->present) return;
  int participant = reg >= FNXS_R_PARTICIPANT && reg < FNXS_R_PARTICIPANT + 9 * 8;
  switch (reg) {
    case FNXS_R_COMMAND:
      if (!(v & 1)) f->reg[reg] = 0;
      else if (!is_on(f)) turn_on(s, f);
      return;
    case FNXS_R_ERRORS: f->reg[reg] &= ~v; return;
    case FNXS_R_CADENCE: f->reg[reg] = v; return;
    default: break;
  }
  if (is_on(f)) { f->reg[FNXS_R_ERRORS] |= PEERS_ERR_REFUSED; return; }
  if (reg == FNXS_R_NUMBER) f->reg[reg] = v & 0xF07;
  else if (reg == FNXS_R_SESSION) f->reg[reg] = v & 0xFFFF;
  else if (reg == FNXS_R_BELL || reg == FNXS_R_BELL + 1) f->reg[reg] = v;
  else if (participant && reg % 8 < 6) f->reg[reg] = v;
  else if (participant && reg % 8 == 6) f->reg[reg] = v & 1;
}

/* ------------------------------------------------------------------ bells (contract §3) */
static uint32_t ring_lines(const struct peer *f) { return 1u << (f->reg[FNXS_R_NUMBER] >> 8 & 15); }

static void ring_bell(struct peer *f, struct peer_way *w) {
  uint64_t v = (uint64_t)w->tail | (uint64_t)w->head << 24 | (uint64_t)f->reg[FNXS_R_SESSION] << 48;
  __atomic_store_n(w->bell_out, v, __ATOMIC_RELEASE);                          /* after the lines */
  w->told = w->head;
  f->reg[COUNT_BELLS]++;
}

/* how far `now` is after `before`; 0 if it is not after */
static uint32_t ahead(uint32_t now, uint32_t before) { uint32_t d = (now - before) & MASK24; return d < 0x800000u ? d : 0; }

static void look(struct peer *f, struct peer_way *w) {
  uint64_t v = __atomic_load_n(w->bell_in, __ATOMIC_ACQUIRE);
  uint32_t tail = (uint32_t)v & MASK24, head = (uint32_t)(v >> 24) & MASK24;
  if (v >> 48 != f->reg[FNXS_R_SESSION]) return;
  if (ahead(tail, w->seen)) {
    if (((tail - w->head) & MASK24) > ring_lines(f)) f->reg[FNXS_R_ERRORS] |= PEERS_ERR_BELL; else w->seen = tail;
  }
  if (ahead(head, w->freed)) {
    if (ahead(head, w->freed) > ((w->tail - w->freed) & MASK24)) f->reg[FNXS_R_ERRORS] |= PEERS_ERR_BELL; else w->freed = head;
  }
}

/* ------------------------------------------------------------------ sending (contract §2, rule 2) */
static void put16(uint8_t *p, uint32_t v) { p[0] = (uint8_t)v; p[1] = (uint8_t)(v >> 8); }
static void put32(uint8_t *p, uint32_t v) { put16(p, v); put16(p + 2, v >> 16); }
static uint32_t get16(const uint8_t *p) { return p[0] | (uint32_t)p[1] << 8; }
static uint32_t get32(const uint8_t *p) { return get16(p) | get16(p + 2) << 16; }

static void write_lines(uint8_t *ring, uint32_t size, uint32_t pos, const uint8_t *d, uint32_t lines) {
  for (uint32_t i = lines; i-- > 0;) memcpy(ring + 64 * (size_t)((pos + i) & (size - 1)), d + 64 * (size_t)i, 64);          /* the header last */
}

static void close_header(uint8_t *message, unsigned lines) {                   /* the CRC: the lines of the lot, then the header with crc = 0 */
  put32(message + 20, 0);
  put32(message + 20, ~fnxs_crc(fnxs_crc(0xFFFFFFFFu, message + 64, 64 * (size_t)lines), message, 64));
}

/* the message goes to memory wrong, and right later (or never) */
static void spoil(struct peer *f, struct peer_way *w, uint8_t *message, uint32_t lines) {
  memcpy(f->repair.d, message, 64 * (size_t)lines);
  f->repair.ring = w->out; f->repair.to = f->fault.to; f->repair.pos = w->tail; f->repair.lines = lines; f->repair.wait = f->fault.repair_after;
  if (f->fault.kind == PEERS_BAD_CRC) {
    unsigned bit = f->fault.flip;
    uint8_t *at = bit >= 32 && lines > 1 ? message + 64 * (size_t)(lines - 1) + (bit - 32) / 8 % 64 : message + 20 + bit % 32 / 8;
    *at ^= (uint8_t)(1u << bit % 8);
  }
  if (f->fault.kind == PEERS_OLD_SESSION) { put16(message + 2, f->reg[FNXS_R_SESSION] - 1); close_header(message, lines - 1); }
  if (f->fault.kind == PEERS_OLD_PLACE) { put32(message + 4, ((w->tail - ring_lines(f)) & MASK24) | get32(message + 4) >> 24 << 24); close_header(message, lines - 1); }
  if (f->fault.kind != PEERS_BELL_FIRST) write_lines(w->out, ring_lines(f), w->tail, message, lines);
  f->fault.kind = PEERS_GOOD;
  f->faults++;
}

int peers_send(struct peers *s, int me, int to, uint16_t lot, uint16_t run, uint32_t k, unsigned lines, const void *data) {
  struct peer *f = &s->fpga[me];
  uint8_t message[(FNXS_MAX_LINES + 1) * 64];
  if (!is_on(f)) return -1;
  if (!active(f, to)) { f->reg[FNXS_R_ERRORS] |= PEERS_ERR_NOBODY; return -1; }
  if (lines > FNXS_MAX_LINES) { f->reg[FNXS_R_ERRORS] |= PEERS_ERR_LOT; return -1; }
  struct peer_way *w = &f->way[to];
  look(f, w);
  if (((w->tail - w->freed) & MASK24) + 1 + lines > ring_lines(f)) { f->reg[COUNT_NO_ROOM]++; return 0; }
  uint32_t credits = w->give_w - w->give_r;
  if (credits > 16) credits = 16;
  memset(message, 0, 64);
  put16(message, FNXS_MAGIC); put16(message + 2, f->reg[FNXS_R_SESSION]);
  put32(message + 4, w->tail | (uint32_t)me << 24);
  put16(message + 8, lot); put16(message + 10, run); put32(message + 12, k);
  message[16] = (uint8_t)lines; message[17] = (uint8_t)credits;
  for (uint32_t i = 0; i < credits; i++) put16(message + 32 + 2 * i, w->give[w->give_r++ % PEERS_CREDITS]);
  if (lines) memcpy(message + 64, data, 64 * (size_t)lines);
  close_header(message, lines);
  int bad = f->fault.kind != PEERS_GOOD && f->fault.kind != PEERS_LOST_CREDIT && f->fault.to == to && !f->repair.wait && (!f->fault.only_credits || !lines);
  if (bad) spoil(f, w, message, lines + 1);
  else write_lines(w->out, ring_lines(f), w->tail, message, lines + 1);
  w->tail = (w->tail + 1 + lines) & MASK24;
  f->reg[COUNT_SENT]++; f->reg[COUNT_LINES] += lines; f->reg[COUNT_CREDITS_ONLY] += lines == 0;
  ring_bell(f, w);
  return 1;
}

/* ------------------------------------------------------------------ receiving (contract, rules 1 and 3) */
static int odd_header(const uint8_t *t) {      /* the fields that are 0 in a header written as in the contract */
  unsigned any = t[18] | t[19];
  for (int i = 24; i < 32; i++) any |= t[i];
  for (int i = 32 + 2 * t[17]; i < 64; i++) any |= t[i];
  for (int i = 8; i < 16 && !t[16]; i++) any |= t[i];                          /* credits only: no lot */
  return any != 0;
}

int peers_receive(struct peers *s, int me, int from, struct fnxs_lot *l) {
  struct peer *f = &s->fpga[me];
  if (!is_on(f) || !active(f, from)) return 0;
  struct peer_way *w = &f->way[from];
  uint32_t size = ring_lines(f);
  look(f, w);
  while (w->seen != w->head) {
    uint8_t t[64];
    uint32_t waiting = (w->seen - w->head) & MASK24, sum = 0xFFFFFFFFu, crc;
    memcpy(t, w->in + 64 * (size_t)(w->head & (size - 1)), 64);
    unsigned lines = t[16], credits = t[17];
    int good = get16(t) == FNXS_MAGIC && get16(t + 2) == f->reg[FNXS_R_SESSION] && (get32(t + 4) & MASK24) == w->head && t[7] == (from == FNXS_HOST ? 255 : from) &&
               credits <= 16 && 1 + lines <= waiting;
    for (unsigned i = 0; good && i < lines; i++) {                             /* copied first, checked on the copy: the other may still be writing */
      memcpy(l->d + 64 * (size_t)i, w->in + 64 * (size_t)((w->head + 1 + i) & (size - 1)), 64);
      sum = fnxs_crc(sum, l->d + 64 * (size_t)i, 64);
    }
    crc = get32(t + 20);
    put32(t + 20, 0);
    if (!good || ~fnxs_crc(sum, t, 64) != crc) { f->reg[COUNT_REREADS]++; return 0; }
    if (w->got_w - w->got_r + credits > PEERS_CREDITS) return 0;               /* the caller must take them first */
    for (unsigned i = 0; i < credits; i++) w->got[w->got_w++ % PEERS_CREDITS] = (uint16_t)get16(t + 32 + 2 * i);
    w->head = (w->head + 1 + lines) & MASK24;
    f->reg[COUNT_RECEIVED]++; f->reg[COUNT_LINES_IN] += lines;
    f->odd += (uint64_t)odd_header(t);
    if (((w->head - w->told) & MASK24) >= size / 4) ring_bell(f, w);
    if (!lines) continue;
    l->lot = (uint16_t)get16(t + 8); l->run = (uint16_t)get16(t + 10); l->k = get32(t + 12); l->lines = lines;
    return 1;
  }
  return 0;
}

/* ------------------------------------------------------------------ credits */
int peers_give_back(struct peers *s, int me, int to, uint16_t lot) {
  struct peer *f = &s->fpga[me];
  struct peer_way *w = &f->way[to];
  if (f->fault.kind == PEERS_LOST_CREDIT && f->fault.to == to) { f->fault.kind = PEERS_GOOD; f->faults++; return 1; }
  if (w->give_w - w->give_r >= PEERS_CREDITS) return 0;
  w->give[w->give_w++ % PEERS_CREDITS] = lot;
  return 1;
}

int peers_take_credit(struct peers *s, int me, int from, uint16_t *lot) {
  struct peer_way *w = &s->fpga[me].way[from];
  if (w->got_w == w->got_r) return 0;
  *lot = w->got[w->got_r++ % PEERS_CREDITS];
  return 1;
}

void peers_flush(struct peers *s, int me) {
  struct peer *f = &s->fpga[me];
  if (!is_on(f)) return;
  for (int p = 0; p <= FNXS_HOST; p++)
    while (active(f, p) && f->way[p].give_w != f->way[p].give_r && peers_send(s, me, p, 0, 0, 0, 0, NULL) == 1) {}
  if (f->repair.wait && --f->repair.wait == 0) write_lines(f->repair.ring, ring_lines(f), f->repair.pos, f->repair.d, f->repair.lines);
  f->bell_turn = (f->bell_turn + 1) % 9;                                       /* an FPGA repeats its last bell, one participant at a time */
  if (active(f, f->bell_turn)) ring_bell(f, &f->way[f->bell_turn]);
}

int peers_repair(struct peers *s, int me) {
  struct peer *f = &s->fpga[me];
  if (!is_on(f) || !f->repair.wait) return 0;
  struct peer_way *w = &f->way[f->repair.to];
  look(f, w);
  if (ahead(w->freed, f->repair.pos)) return -1;
  f->repair.wait = 0;
  write_lines(f->repair.ring, ring_lines(f), f->repair.pos, f->repair.d, f->repair.lines);
  return 0;
}

int peers_idle(const struct peers *s, int me) {
  const struct peer *f = &s->fpga[me];
  if (f->repair.wait) return 0;
  for (int p = 0; p <= FNXS_HOST; p++) if (f->way[p].give_w != f->way[p].give_r) return 0;
  return 1;
}
