/* The port towards the real CL (include/fnx_cl.h). Contracts: docs/rtl-fpga/contratti/CL.md, with the changes of
 * docs/rtl-fpga/cl-v4-exchange/RISULTATI.md §3; docs/rtl-fpga/scambio-pcim/SCAMBIO.md, rules 7-9. */
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../include/fnx_cl.h"
#include "../include/fnx_v4_map.h"
#include "aws.h"

#define MOST (V4_DMA_MOST / V4_DMA_BYTES)       /* words in one call of the DMA */
#define WRITES_LAND_NS 100000000u               /* a DMA write that has not arrived after this long is lost */
#define CLOCK_STARTS_NS 1000000u        /* after an AFI has been loaded the cores have their clock in 0.4 ms at most: CL.md §2 */
#define LOOKS 8                 /* at a register just written: if the shell lets a read overtake a write is not documented */
#define DIRECT 16u              /* registers of the machine with an address of their own on BAR0 */

struct fnx_cl {
  struct xs_machine xs;         /* first, see write_exchange. Registers, rings and DMA of FPGA i are those of slot xs.slot[i] */
  struct board b[XS_MAX_FPGAS];
  uint64_t rereads;             /* of the times before the last reset */
  int refused;                  /* xs.register_errors at the last reset: it never goes back to 0 */
  uint32_t before[XS_MAX_FPGAS];        /* the errors that the last reset has found in the CL */
  int on;
  void (*write_unseen)(void *ctx, int f, unsigned reg, uint32_t v);     /* that of xs */
  struct fnxs_lot lot;
};

static int fail(char *err, int code, const char *f, ...) __attribute__((format(printf, 3, 4)));
static int fail(char *err, int code, const char *f, ...) {
  va_list a;
  va_start(a, f);
  vsnprintf(err, FNX_TEXT, f, a);
  va_end(a);
  return code;
}
#define TRY(x) do { int e_ = (x); if (e_) return e_; } while (0)

/* ---- registers of the CL ---- */
static int poke(fnx_cl *c, uint32_t f, uint32_t offset, uint32_t v, char *err) {
  return aws_poke(&c->b[f], offset, v) ? fail(err, FNXRT_EBACKEND, "FPGA %u (slot %d): register %#x cannot be written", f, c->xs.slot[f], offset) : 0;
}
static int does_not_answer(const fnx_cl *c, uint32_t f, char *err) {
  return fail(err, FNXRT_EMACHINE, "FPGA %u (slot %d) does not answer: load its AFI again", f, c->xs.slot[f]);
}
/* An access that the CL does not answer in time is ended by the shell, and nobody says so: a write is thrown away, a read is all ones
 * (AWS_Shell_Interface_Specification.md; How_To_Detect_Shell_Timeout.md). So all ones are never believed, here and in cl_read, however many
 * times they come: whoever can really find them in a register has another way to know. In the same way the CL itself answers for the bridge, while
 * the cores have no clock: V4_CL_NO_CLOCK is believed only if they have it. */
static int has_clock(fnx_cl *c, uint32_t f, uint32_t *clock, char *err);
static int peek(fnx_cl *c, uint32_t f, uint32_t offset, uint32_t *v, char *err) {
  for (int i = 0; i < LOOKS; i++) {
    if (aws_peek(&c->b[f], offset, v)) return fail(err, FNXRT_EBACKEND, "FPGA %u (slot %d): register %#x cannot be read", f, c->xs.slot[f], offset);
    if (*v == UINT32_MAX) continue;
    return *v == V4_CL_NO_CLOCK && offset < V4_CL_EXCHANGE && offset != V4_CL_CLOCK ? has_clock(c, f, &(uint32_t){0}, err) : 0;
  }
  return does_not_answer(c, f, err);
}
/* The clock of the cores is not that of the shell, and can go away: then the DMA moves nothing, and says that all is well */
static int has_clock(fnx_cl *c, uint32_t f, uint32_t *clock, char *err) {
  TRY(peek(c, f, V4_CL_CLOCK, clock, err));
  if (!*clock || (*clock & (V4_CLOCK_THERE | V4_CLOCK_LOST)) == V4_CLOCK_THERE) return 0;
  return fail(err, FNXRT_EMACHINE, "FPGA %u (slot %d): the clock of its cores %s: load its AFI again", f, c->xs.slot[f], *clock & V4_CLOCK_LOST ? "has been lost" : "is not there");
}
static int write_and_look(fnx_cl *c, uint32_t f, uint32_t offset, uint32_t v, uint32_t wanted, char *err) {
  uint32_t got = ~wanted;
  TRY(poke(c, f, offset, v, err));
  for (int i = 0; i < LOOKS && got != wanted; i++) TRY(peek(c, f, offset, &got, err));
  return got == wanted ? 0 : fail(err, FNXRT_EMACHINE, "FPGA %u (slot %d): register %#x is %#x after writing %#x", f, c->xs.slot[f], offset, got, v);
}

/* ---- words ---- */
static int is_direct(uint32_t a) { return a - V4_MACHINE(V4_Z_REG, 0) < DIRECT; }
static uint32_t direct(uint32_t a) { return V4_CL_DIRECT + 4 * (a - V4_MACHINE(V4_Z_REG, 0)); }

/* What is written may have been thrown away: it is looked at again, and the words of the cores go through the DMA also when they are few, because
 * there the CL counts those that arrive. Not the start: without it the run does not move. */
static int write_register(fnx_cl *c, uint32_t f, uint32_t a, uint32_t v, char *err) {
  if (a == V4_MACHINE(V4_Z_REG, V4_R_START)) return poke(c, f, direct(a), v, err);
  return write_and_look(c, f, direct(a), v, v, err);
}
static int move_words(fnx_cl *c, uint32_t f, uint32_t a, const uint64_t *d, uint32_t n, char *err) {
  if (!aws_dma_write(&c->b[f], (uint64_t)a * V4_DMA_BYTES, d, (size_t)n * V4_DMA_BYTES)) return 0;
  return fail(err, FNXRT_EBACKEND, "FPGA %u (slot %d): the DMA of %u words to %#x has failed", f, c->xs.slot[f], n, a);
}
/* nobody says that the driver comes back only when the words are all there: they are counted */
static int words_arrive(fnx_cl *c, uint32_t f, uint32_t a, uint32_t before, uint32_t n, char *err) {
  const uint64_t since = aws_now();
  for (;;) {
    const int late = aws_now() - since > WRITES_LAND_NS;                /* before the count: this process may have been still in between */
    uint32_t now = 0;
    const int e = peek(c, f, V4_CL_WORDS, &now, err);
    if (!e && now - before == n) return 0;
    if (late) return e ? e : fail(err, FNXRT_EMACHINE, "FPGA %u (slot %d): %u words written to %#x, %u have arrived", f, c->xs.slot[f], n, a, now - before);
    aws_relax();
  }
}
static int write_block(fnx_cl *c, uint32_t f, uint32_t a, const uint64_t *d, uint32_t n, char *err) {
  uint64_t nothing = 0;                         /* not const: the driver wants to be able to write in the pages that it is given (cdev_sgdma.c) */
  uint32_t before = 0, more = 0;
  TRY(peek(c, f, V4_CL_WORDS, &before, err));
  if (before + n == UINT32_MAX) {               /* once every 2^32 words: that count would not be believed, so one word more jumps over it */
    more = 1;                                   /* a 0 clears no error */
    TRY(move_words(c, f, V4_MACHINE(V4_Z_REG, V4_R_ERRORS), &nothing, more, err));
  }
  TRY(move_words(c, f, a, d, n, err));
  return words_arrive(c, f, a, before, n + more, err);
}

static int cl_write(void *x, uint32_t f, uint32_t a, const uint64_t *d, uint32_t n, char *err) {
  fnx_cl *c = x;
  if (n == 1 && is_direct(a) && *d < UINT32_MAX) return write_register(c, f, a, (uint32_t)*d, err);
  for (uint32_t i = 0; i < n; i += MOST) TRY(write_block(c, f, a + i, d + i, n - i < MOST ? n - i : MOST, err));
  return 0;
}
static int cl_read(void *x, uint32_t f, uint32_t a, uint64_t *d, uint32_t n, char *err) {
  fnx_cl *c = x;
  if (n == 1 && is_direct(a)) {
    uint32_t v = 0;
    const int e = peek(c, f, direct(a), &v, err);
    *d = v;
    if (v != UINT32_MAX) return e;
    /* 32 ones: the DMA gives the register with 32 zeros above, or 64 ones */
    return aws_dma_read(&c->b[f], (uint64_t)a * V4_DMA_BYTES, d, V4_DMA_BYTES) || *d == UINT64_MAX ? e : 0;
  }
  for (uint32_t i = 0; i < n; i += MOST)
    if (aws_dma_read(&c->b[f], (uint64_t)(a + i) * V4_DMA_BYTES, d + i, (size_t)(n - i < MOST ? n - i : MOST) * V4_DMA_BYTES))
      return fail(err, FNXRT_EBACKEND, "FPGA %u (slot %d): the DMA from %#x has failed", f, c->xs.slot[f], a + i);
  TRY(has_clock(c, f, &(uint32_t){0}, err));
  for (uint32_t i = 0; i < n; i++) if (d[i] == UINT64_MAX) return does_not_answer(c, f, err);  /* a core and the sizes never hold 64 ones */
  return 0;
}

/* ---- batches and credits ---- */
static int host_error(fnx_cl *c, char *err) {
  static const char *const what[] = {"a bell that cannot be", "too many credits to give back", "a batch of too many lines"};
  const uint32_t e = c->xs.host.error;
  return e ? fail(err, FNXRT_EMACHINE, "the exchange, on the host: %s", what[e & 1 ? 0 : e & 2 ? 1 : 2]) : 0;
}
static int cl_send(void *x, uint32_t f, const fnx_batch *b, int *gone, char *err) {
  fnx_cl *c = x;
  *gone = fnxs_send(&c->xs.host, (int)f, b->lot, b->run, b->k, b->lines, b->d) == 1;
  return host_error(c, err);
}
static int cl_receive(void *x, uint32_t f, fnx_batch *b, int *got, char *err) {
  fnx_cl *c = x;
  if ((*got = fnxs_receive(&c->xs.host, (int)f, &c->lot))) {
    b->lot = c->lot.lot;
    b->run = c->lot.run;
    b->k = c->lot.k;
    b->lines = c->lot.lines;
    memcpy(b->d, c->lot.d, 64 * (size_t)c->lot.lines);
  }
  return host_error(c, err);
}
static int cl_give_back(void *x, uint32_t f, uint16_t lot, char *err) {
  fnx_cl *c = x;
  return fnxs_give_back(&c->xs.host, (int)f, lot) ? 0 : host_error(c, err);
}
static int cl_take_credit(void *x, uint32_t f, uint16_t *lot, int *got, char *err) {
  (void)err;
  *got = fnxs_take_credit(&((fnx_cl *)x)->xs.host, (int)f, lot);
  return 0;
}
static int cl_flush(void *x, char *err) {
  fnx_cl *c = x;
  fnxs_flush(&c->xs.host);
  return host_error(c, err);
}

/* ---- errors ---- */
static int exchange_reached(fnx_cl *c, char *err) {
  return c->xs.register_errors == c->refused ? 0 : fail(err, FNXRT_EBACKEND, "a register of the exchange cannot be reached");
}
static int cl_check(void *x, char *err) {
  fnx_cl *c = x;
  TRY(host_error(c, err));
  TRY(exchange_reached(c, err));
  for (uint32_t f = 0; f < (uint32_t)c->xs.host.n; f++) {
    uint32_t cl = 0, exchange = 0;
    TRY(peek(c, f, V4_CL_ERRORS, &cl, err));
    TRY(peek(c, f, V4_CL_EXCHANGE + 4 * FNXS_R_ERRORS, &exchange, err));
    if (cl | exchange)
      return fail(err, FNXRT_EMACHINE, "FPGA %u (slot %d): errors %#x of the CL (%#x before the last reset), %#x of the exchange", f, c->xs.slot[f], cl,
                  c->before[f], exchange);
  }
  return 0;
}

/* since the opening; FNX_REREADS_UNKNOWN if a card has not answered, now or before a reset, which puts its count back to 0 */
static uint64_t count_rereads(fnx_cl *c) {
  uint64_t n = c->rereads;
  if (!c->on || n == FNX_REREADS_UNKNOWN) return n;
  n += c->xs.host.rereads;
  for (uint32_t f = 0; f < (uint32_t)c->xs.host.n; f++) {
    char text[FNX_TEXT];
    uint32_t v = 0;
    if (peek(c, f, V4_CL_EXCHANGE + 4 * V4_X_REREADS, &v, text)) return FNX_REREADS_UNKNOWN;
    n += v;
  }
  return n;
}
static int cl_rereads(void *x, uint64_t *n, char *err) {
  (void)err;
  *n = count_rereads(x);
  return 0;
}

/* ---- as just turned on ---- */
/* The registers of the exchange are written by fnxs_host.h, that does not look at them again: with an address that has been lost the FPGA would
 * write anywhere in the memory of the host. So it passes from here, and the exchange is not turned on if one of them is not what it should be. */
static void write_exchange(void *ctx, int f, unsigned reg, uint32_t v) {
  fnx_cl *c = ctx;                                                      /* that of xs is the machine: the first member */
  if (reg == FNXS_R_COMMAND && v && c->xs.register_errors != c->refused) return;
  c->write_unseen(ctx, f, reg, v);
  for (int i = 0; i < LOOKS; i++) if (c->xs.host.p.read(ctx, f, reg) == v) return;
  c->xs.register_errors++;
}
static int does_not_stop(fnx_cl *c, char *err) {
  size_t n = (size_t)snprintf(err, FNX_TEXT, "the exchange does not stop, load the AFI again: slot");
  for (int f = 0; f < c->xs.host.all && n < FNX_TEXT; f++)
    if (fnxs_status(&c->xs.host, f) != FNXS_STOPPED) n += (size_t)snprintf(err + n, FNX_TEXT - n, " %d", c->xs.slot[f]);
  return FNXRT_EMACHINE;
}
/* The five steps of cl-v4-exchange/RISULTATI.md §3, on every FPGA that has the exchange, those that the program does not use too; the
 * fifth, the load, belongs to the caller. The circuit does not check that the exchange is off when the cores are reset. */
static int cl_reset(void *x, char *err) {
  fnx_cl *c = x;
  struct fnxs_host *h = &c->xs.host;
  const uint32_t all = (uint32_t)h->all;
  int bad;
  c->rereads = count_rereads(c);                                        /* turning on puts the counters back to 0 */
  c->on = 0;
  if (fnxs_turn_off(h)) return does_not_stop(c, err);
  for (uint32_t f = 0; f < all; f++) {
    TRY(write_and_look(c, f, V4_CL_RESET, 1, 1, err));
    TRY(write_and_look(c, f, V4_CL_RESET, 0, 0, err));
  }
  for (uint32_t f = 0; f < all; f++) {                                  /* they never go off by themselves, not even with a load */
    TRY(peek(c, f, V4_CL_ERRORS, &c->before[f], err));
    TRY(write_and_look(c, f, V4_CL_ERRORS, V4_CL_ALL_ERRORS, 0, err));
  }
  h->p.wait_us(h->p.ctx, 1000);
  c->refused = c->xs.register_errors;
  bad = fnxs_turn_on(h);
  TRY(exchange_reached(c, err));
  if (bad) return fail(err, FNXRT_EMACHINE, "the exchange does not turn on");
  c->on = 1;
  return cl_check(c, err);
}

static uint64_t cl_now(void *x) { (void)x; return aws_now(); }
static void cl_relax(void *x) { (void)x; aws_relax(); }

/* ---- opening and closing ---- */
static int wait_for_clock(fnx_cl *c, uint32_t f, uint32_t *clock, char *err) {
  const uint64_t since = aws_now();
  for (;;) {
    const int late = aws_now() - since > CLOCK_STARTS_NS, e = has_clock(c, f, clock, err);
    if (!e || late) return e;
    aws_relax();
  }
}
static int prepare(fnx_cl *c, char *err) {
  uint32_t first = 0, clock = 0;
  for (uint32_t f = 0; f < (uint32_t)c->xs.host.all; f++) {
    const char *wrong = aws_attach(&c->b[f], c->xs.slot[f]);
    uint32_t id = 0, version = 0;
    if (wrong) return fail(err, FNXRT_EBACKEND, "slot %d: %s", c->xs.slot[f], wrong);
    TRY(wait_for_clock(c, f, &clock, err));
    TRY(peek(c, f, V4_CL_ID, &id, err));
    TRY(peek(c, f, V4_CL_VERSION, &version, err));
    if (id != V4_CL_IDENTITY || version != V4_CL_VERSION_1)
      return fail(err, FNXRT_EBACKEND, "slot %d: identity %#x, version %u: it is not the CL of this program", c->xs.slot[f], id, version);
    if (!f) first = clock;
    if (clock != first) return fail(err, FNXRT_EBACKEND, "slot %d: its cores run at %u tenths of MHz, those of slot %d at %u: they are not the same AFI", c->xs.slot[f],
                                    clock >> V4_CLOCK_SHIFT, c->xs.slot[0], first >> V4_CLOCK_SHIFT);
  }
  return cl_reset(c, err);
}
int fnx_cl_open(fnx_cl **cl, const struct xs_config *config, char *err) {
  fnx_cl *c = calloc(1, sizeof *c);
  int e;
  *cl = NULL;
  if (!c) return fail(err, FNXRT_EMEMORY, "host memory exhausted");
  for (int f = 0; f < XS_MAX_FPGAS; f++) c->b[f] = NO_BOARD;
  if (xs_open(&c->xs, config)) {
    e = fail(err, FNXRT_EBACKEND, "%s", c->xs.error);
    free(c);
    return e;
  }
  c->write_unseen = c->xs.host.p.write;
  c->xs.host.p.write = write_exchange;
  if ((e = prepare(c, err))) {
    char closing[FNX_TEXT];
    (void)fnx_cl_close(c, NULL, closing);                               /* the first error is the one to tell */
    return e;
  }
  *cl = c;
  return 0;
}
void fnx_cl_port(fnx_cl *c, fnx_port *p) {
  *p = (fnx_port){.x = c, .fpgas = (uint32_t)c->xs.host.n, .write = cl_write, .read = cl_read, .send = cl_send, .receive = cl_receive,
                  .give_back = cl_give_back, .take_credit = cl_take_credit, .flush = cl_flush, .check = cl_check, .reset = cl_reset,
                  .now = cl_now, .relax = cl_relax, .rereads = cl_rereads};
}
int fnx_cl_close(fnx_cl *c, uint64_t *rereads, char *err) {
  int e = 0;
  if (rereads) *rereads = count_rereads(c);
  if (xs_close(&c->xs)) e = fail(err, FNXRT_EMACHINE, "%s", c->xs.error);
  for (int f = 0; f < XS_MAX_FPGAS; f++) aws_detach(&c->b[f]);
  free(c);
  return e;
}
