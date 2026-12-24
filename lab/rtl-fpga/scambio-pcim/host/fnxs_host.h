/* Exchange between FPGAs, the host part. Contract: docs/rtl-fpga/scambio-pcim/SCAMBIO.md.
 *
 * One file only, in C. It does not know how the registers are reached nor how the memory is obtained: whoever uses it says so.
 * No traffic function waits: the caller loops. The host must always empty its rings, even while it waits to
 * send (rule 5): it is enough to call fnxs_flush and fnxs_receive often.
 *
 * Order of use (rule 7):  fnxs_turn_off -> (rst and loading of the cores if the transport was not empty, always if the program
 * has just started) -> fnxs_turn_on -> fnxs_send / fnxs_receive / fnxs_give_back / fnxs_take_credit / fnxs_flush. */
#ifndef FNXS_HOST_H
#define FNXS_HOST_H
#include <stdint.h>
#include <string.h>
#ifdef __SSE4_2__
#include <nmmintrin.h>
#endif

#define FNXS_MAGIC 0x5846u
#define FNXS_IDENTITY 0x464E5853u
#define FNXS_HOST 8          /* the host as a participant in the tables; in the ports and in the headers it is 255 */
#define FNXS_MAX_LINES 255
#define FNXS_CREDIT_QUEUE 1024
enum { FNXS_R_ID = 0, FNXS_R_VERSION = 1, FNXS_R_COMMAND = 2, FNXS_R_STATUS = 3, FNXS_R_ERRORS = 4, FNXS_R_NUMBER = 5, FNXS_R_SESSION = 6,
       FNXS_R_CADENCE = 7, FNXS_R_BELL = 8, FNXS_R_COUNTERS = 16, FNXS_R_PARTICIPANT = 32 };
enum { FNXS_ON = 1, FNXS_STOPPED = 2, FNXS_IDLE = 4 };

struct fnxs_platform {                 /* the three things needed from outside */
  void *ctx;
  uint32_t (*read)(void *ctx, int fpga, unsigned reg);
  void (*write)(void *ctx, int fpga, unsigned reg, uint32_t v);
  void (*wait_us)(void *ctx, unsigned us);
};

struct fnxs_host {
  struct fnxs_platform p;
  int n;                                  /* FPGAs of this exchange, 1-8 */
  int all;                              /* FPGAs of the machine that have the module, n-8: fnxs_turn_off turns them all off, even those left
                                             on by an earlier program and that this one does not use (rule 8). Without it, fnxs_turn_off says -1 */
  int a;                                  /* log2 of the lines of a ring, 9-15 */
  uint8_t *virt[9];                        /* zone of every reader (0-7 FPGAs, 8 host), fnxs_zone_bytes(a) bytes, aligned to fnxs_zone_bytes(a)/2 */
  uint64_t phys[9];                        /* its address on the bus */
  uint32_t cadence;                       /* register 7; 0 = the starting values */
  uint32_t pos0;                          /* first position: not 0 only in the tests */
  /* state */
  uint16_t session;
  struct {
    uint32_t tail, head_to, head, told;  /* where I write; how far it has read; where I read; what I have told it */
    uint32_t peer_tail;                     /* tail of its bell */
    uint16_t give_back[FNXS_CREDIT_QUEUE]; uint32_t rw, rr;    /* credits to give back to it */
    uint16_t got_back[FNXS_CREDIT_QUEUE]; uint32_t aw, ar;    /* credits it has given back */
  } f[8];
  uint64_t sent, messages, rereads;  /* messages sent, good ones received; attempts that went wrong */
  uint32_t error;                        /* bit 0 impossible bell, 1 credit queue full, 2 lot of more than 255 lines */
};

struct fnxs_lot { uint16_t lot, run; uint32_t k; unsigned lines; uint8_t d[FNXS_MAX_LINES * 64]; };

/* ------------------------------------------------------------------ memory: the zone of a reader */
static inline uint64_t fnxs_ring_bytes(int a) { return (uint64_t)64 << a; }
static inline uint64_t fnxs_zone_bytes(int a) { return 16 * fnxs_ring_bytes(a); }          /* 8 rings, then the bells; A = 11: 2 MiB */
static inline uint64_t fnxs_ring_offset(int a, int place) { return (uint64_t)place * fnxs_ring_bytes(a); }
static inline uint64_t fnxs_bell_offset(int a) { return 8 * fnxs_ring_bytes(a); }
/* the place of the writer in the zone of the reader: the host sits in the place of the FPGA itself */
static inline int fnxs_place(int writer, int reader) { return writer == FNXS_HOST ? reader : writer; }

/* ------------------------------------------------------------------ CRC-32C, without start value nor inversion */
static inline uint32_t fnxs_crc(uint32_t s, const void *data, size_t n) {
  const uint8_t *b = (const uint8_t *)data;
#ifdef __SSE4_2__
  uint64_t s64 = s;
  for (; n >= 8; n -= 8, b += 8) { uint64_t v; memcpy(&v, b, 8); s64 = _mm_crc32_u64(s64, v); }
  s = (uint32_t)s64;
#endif
  while (n--) { s ^= *b++; for (int i = 0; i < 8; i++) s = (s >> 1) ^ (0x82F63B78u & (0u - (s & 1))); }
  return s;
}

static inline uint32_t fnxs_advance(uint32_t newer, uint32_t older) {      /* how far it moves on; 0 if it is equal or older */
  uint32_t d = (newer - older) & 0xFFFFFF;
  return d & 0x800000 ? 0 : d;
}

static inline void fnxs_ring_bell(struct fnxs_host *h, int i) {
  uint64_t v = (uint64_t)(h->f[i].tail & 0xFFFFFF) | (uint64_t)(h->f[i].head & 0xFFFFFF) << 24 | (uint64_t)h->session << 48;
  uint64_t *c = (uint64_t *)(void *)(h->virt[i] + fnxs_bell_offset(h->a)) + fnxs_place(FNXS_HOST, i);
  __atomic_store_n(c, v, __ATOMIC_RELEASE);                  /* after all the lines */
  h->f[i].told = h->f[i].head;
}

/* ------------------------------------------------------------------ turning on and off (rules 7 and 8) */
/* The status, without the `idle` bit. If the CL does not answer the shell may give all ones (it does so on BAR4, spec l. 219;
 * for the OCL it is not written): that is neither on nor stopped. */
static inline uint32_t fnxs_status(struct fnxs_host *h, int i) { return h->p.read(h->p.ctx, i, FNXS_R_STATUS) & ~(uint32_t)FNXS_IDLE; }

static inline void fnxs_reg64(struct fnxs_host *h, int i, unsigned reg, uint64_t v) {
  h->p.write(h->p.ctx, i, reg, (uint32_t)v); h->p.write(h->p.ctx, i, reg + 1, (uint32_t)(v >> 32));
}

/* Points 1 and 3. 0 = all stopped, the memory can be touched or freed; -1 = one does not stop within 1 s: load the AFI again (or `all` is wrong). */
static inline int fnxs_turn_off(struct fnxs_host *h) {
  int bad = 0;
  if (h->all < h->n || h->all > 8) return -1;
  for (int i = 0; i < h->all; i++) h->p.write(h->p.ctx, i, FNXS_R_COMMAND, 0);
  for (int i = 0; i < h->all; i++) {
    unsigned us = 0;
    while (fnxs_status(h, i) != FNXS_STOPPED && us < 1000000) { h->p.wait_us(h->p.ctx, 10); us += 10; }
    if (us >= 1000000) bad = -1;
  }
  h->p.wait_us(h->p.ctx, 1000);
  return bad;
}

/* Points 4-6: always clears the memory, writes the registers, turns on. To be called after fnxs_turn_off. 0 = all on;
 * -1 = no, and some may be on: call fnxs_turn_off again before touching the memory. If an FPGA of the machine is not stopped,
 * or `a` (9-15), `n` (1-8) or `all` are wrong, it gives -1 without touching anything. */
static inline int fnxs_turn_on(struct fnxs_host *h) {
  uint32_t s = 0;
  if (h->a < 9 || h->a > 15) return -1;
  if (h->n < 1 || h->all < h->n || h->all > 8) return -1;
  for (int i = 0; i < h->all; i++) if (fnxs_status(h, i) != FNXS_STOPPED) return -1;
  for (int i = 0; i < h->n; i++) {
    uint32_t v = h->p.read(h->p.ctx, i, FNXS_R_SESSION) & 0xFFFF;
    if (h->p.read(h->p.ctx, i, FNXS_R_ID) != FNXS_IDENTITY || h->p.read(h->p.ctx, i, FNXS_R_VERSION) != 1) return -1;
    if (v > s) s = v;
  }
  h->session = (uint16_t)(s >= 0xFFFF ? 1 : s + 1);
  memset(h->f, 0, sizeof h->f);
  h->sent = h->messages = h->rereads = 0; h->error = 0;
  for (int i = 0; i < 8; i++) h->f[i].tail = h->f[i].head_to = h->f[i].head = h->f[i].told = h->f[i].peer_tail = h->pos0;
  for (int i = 0; i < 9; i++) if (i < h->n || i == FNXS_HOST) memset(h->virt[i], 0, fnxs_bell_offset(h->a) + 64);
  __atomic_thread_fence(__ATOMIC_SEQ_CST);
  for (int i = 0; i < h->n; i++) {
    h->p.write(h->p.ctx, i, FNXS_R_NUMBER, (uint32_t)i | (uint32_t)h->a << 8);
    h->p.write(h->p.ctx, i, FNXS_R_SESSION, h->session);
    h->p.write(h->p.ctx, i, FNXS_R_CADENCE, h->cadence ? h->cadence : 48 | 64u << 16);
    fnxs_reg64(h, i, FNXS_R_BELL, h->phys[i] + fnxs_bell_offset(h->a));
    for (int p = 0; p < 9; p++) {
      unsigned r = FNXS_R_PARTICIPANT + 8 * (unsigned)p;
      int present = p == FNXS_HOST || (p < h->n && p != i);
      if (present) {
        fnxs_reg64(h, i, r + 0, h->phys[p] + fnxs_ring_offset(h->a, fnxs_place(i, p)));
        fnxs_reg64(h, i, r + 2, h->phys[i] + fnxs_ring_offset(h->a, fnxs_place(p, i)));
        fnxs_reg64(h, i, r + 4, h->phys[p] + fnxs_bell_offset(h->a));
      }
      h->p.write(h->p.ctx, i, r + 6, (uint32_t)present);
    }
  }
  for (int i = 0; i < h->n; i++) {
    h->p.write(h->p.ctx, i, FNXS_R_COMMAND, 1);
    if (fnxs_status(h, i) != FNXS_ON) return -1;
  }
  return 0;
}

/* ------------------------------------------------------------------ traffic */
static inline void fnxs_look(struct fnxs_host *h, int i) {
  uint64_t v = __atomic_load_n((uint64_t *)(void *)(h->virt[FNXS_HOST] + fnxs_bell_offset(h->a)) + i, __ATOMIC_ACQUIRE);
  if ((v >> 48) != h->session) return;
  uint32_t tail = (uint32_t)(v & 0xFFFFFF), head = (uint32_t)(v >> 24 & 0xFFFFFF);
  if (fnxs_advance(tail, h->f[i].peer_tail)) {
    if (((tail - h->f[i].head) & 0xFFFFFF) <= (1u << h->a)) h->f[i].peer_tail = tail; else h->error |= 1;
  }
  uint32_t d = fnxs_advance(head, h->f[i].head_to);
  if (d) { if (d <= ((h->f[i].tail - h->f[i].head_to) & 0xFFFFFF)) h->f[i].head_to = head; else h->error |= 1; }
}

/* One message to FPGA i, with the credits owed to it. 1 = gone, 0 = no room now, -1 = more than 255 lines: it never goes.
 * lines = 0: credits only. */
static inline int fnxs_send(struct fnxs_host *h, int i, uint16_t lot, uint16_t run, uint32_t k, unsigned lines, const void *data) {
  if (lines > FNXS_MAX_LINES) { h->error |= 4; return -1; }
  fnxs_look(h, i);
  uint32_t ring_size = 1u << h->a, used = (h->f[i].tail - h->f[i].head_to) & 0xFFFFFF;
  if (used + 1 + lines > ring_size) return 0;
  uint8_t *ring = h->virt[i] + fnxs_ring_offset(h->a, fnxs_place(FNXS_HOST, i));
  uint32_t pos = h->f[i].tail, n = h->f[i].rw - h->f[i].rr, crc = 0xFFFFFFFFu;
  uint8_t t[64];
  if (n > 16) n = 16;
  for (unsigned r = 0; r < lines; r++) {
    const uint8_t *d = (const uint8_t *)data + 64 * (size_t)r;
    crc = fnxs_crc(crc, d, 64);
    memcpy(ring + 64 * (uint64_t)((pos + 1 + r) & (ring_size - 1)), d, 64);
  }
  memset(t, 0, 64);
  uint32_t w0 = FNXS_MAGIC | (uint32_t)h->session << 16, w1 = (pos & 0xFFFFFF) | 255u << 24, w2 = lot | (uint32_t)run << 16;
  memcpy(t, &w0, 4); memcpy(t + 4, &w1, 4); memcpy(t + 8, &w2, 4); memcpy(t + 12, &k, 4);
  t[16] = (uint8_t)lines; t[17] = (uint8_t)n;
  for (uint32_t j = 0; j < n; j++) memcpy(t + 32 + 2 * j, &h->f[i].give_back[(h->f[i].rr + j) % FNXS_CREDIT_QUEUE], 2);
  crc = ~fnxs_crc(crc, t, 64);
  memcpy(t + 20, &crc, 4);
  memcpy(ring + 64 * (uint64_t)(pos & (ring_size - 1)), t, 64);
  h->f[i].rr += n;
  h->f[i].tail = (pos + 1 + lines) & 0xFFFFFF;
  h->sent++;
  fnxs_ring_bell(h, i);
  return 1;
}

/* The next lot from FPGA i, if there is one. 1 = here it is, 0 = none. The credits it brings end up in fnxs_take_credit. */
static inline int fnxs_receive(struct fnxs_host *h, int i, struct fnxs_lot *l) {
  const uint8_t *ring = h->virt[FNXS_HOST] + fnxs_ring_offset(h->a, i);
  uint32_t ring_size = 1u << h->a;
  fnxs_look(h, i);
  for (;;) {
    uint32_t pos = h->f[i].head, rest = (h->f[i].peer_tail - pos) & 0xFFFFFF, w0, w1, w2, crc, c;
    uint8_t t[64];
    if (!rest) return 0;
    memcpy(t, ring + 64 * (uint64_t)(pos & (ring_size - 1)), 64);
    memcpy(&w0, t, 4); memcpy(&w1, t + 4, 4); memcpy(&w2, t + 8, 4); memcpy(&crc, t + 20, 4);
    unsigned lines = t[16], n = t[17];
    int good = w0 == (FNXS_MAGIC | (uint32_t)h->session << 16) && w1 == (pos | (uint32_t)i << 24) && n <= 16 && 1 + lines <= rest;
    if (good) {
      c = 0xFFFFFFFFu;
      for (unsigned r = 0; r < lines; r++) {
        memcpy(l->d + 64 * (size_t)r, ring + 64 * (uint64_t)((pos + 1 + r) & (ring_size - 1)), 64);
        c = fnxs_crc(c, l->d + 64 * (size_t)r, 64);
      }
      memset(t + 20, 0, 4);
      good = ~fnxs_crc(c, t, 64) == crc;
    }
    if (!good) { h->rereads++; return 0; }                 /* the memory does not have everything yet: try again at the next call */
    if (h->f[i].aw - h->f[i].ar + n > FNXS_CREDIT_QUEUE) { h->error |= 2; return 0; }
    for (unsigned j = 0; j < n; j++) memcpy(&h->f[i].got_back[h->f[i].aw++ % FNXS_CREDIT_QUEUE], t + 32 + 2 * j, 2);
    h->f[i].head = (pos + 1 + lines) & 0xFFFFFF;
    h->messages++;
    if (((h->f[i].head - h->f[i].told) & 0xFFFFFF) >= ring_size / 4) fnxs_ring_bell(h, i);
    if (lines) {
      l->lot = (uint16_t)w2; l->run = (uint16_t)(w2 >> 16); l->lines = lines; memcpy(&l->k, t + 12, 4);
      return 1;
    }
  }
}

/* A credit to give back to FPGA i: it goes with the next lot, or with fnxs_flush. 0 = the queue is full (error of the caller). */
static inline int fnxs_give_back(struct fnxs_host *h, int i, uint16_t lot) {
  if (h->f[i].rw - h->f[i].rr >= FNXS_CREDIT_QUEUE) { h->error |= 2; return 0; }
  h->f[i].give_back[h->f[i].rw++ % FNXS_CREDIT_QUEUE] = lot;
  return 1;
}

/* A credit that FPGA i has given back. 1 = here it is, 0 = none. */
static inline int fnxs_take_credit(struct fnxs_host *h, int i, uint16_t *lot) {
  if (h->f[i].aw == h->f[i].ar) return 0;
  *lot = h->f[i].got_back[h->f[i].ar++ % FNXS_CREDIT_QUEUE];
  return 1;
}

/* Sends by themselves the credits that no lot has carried. To be called at every loop of the program. */
static inline void fnxs_flush(struct fnxs_host *h) {
  for (int i = 0; i < h->n; i++)
    while (h->f[i].rw != h->f[i].rr && fnxs_send(h, i, 0, 0, 0, 0, 0) == 1) {}
}

/* The host has no more credits to give back. That the transport is empty is told by the credits returned, of all the lots (ISA v4 §5.6). */
static inline int fnxs_idle(struct fnxs_host *h) {
  for (int i = 0; i < h->n; i++) if (h->f[i].rw != h->f[i].rr) return 0;
  return 1;
}
#endif
