/* The port towards the real CL (include/fnx_cl.h). Contracts: docs/rtl-fpga/contratti/CL.md, with the changes of
 * docs/rtl-fpga/cl-v4-exchange/RISULTATI.md §3; docs/rtl-fpga/scambio-pcim/SCAMBIO.md, rules 7-9. */
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../include/fnx_cl.h"
#include "../include/fnx_v4_map.h"
#include "aws.h"

#define FEW 4u                  /* fewer words than this go one by one through the OCL */
#define MOST (V4_DMA_MOST / V4_DMA_BYTES)       /* words in one call of the DMA */
#define WRITES_LAND_NS 100000000u               /* a DMA write that has not arrived after this long is lost */
#define DIRECT 16u              /* registers of the machine with an address of their own on BAR0 */

struct fnx_cl {
  struct xs_machine xs;         /* registers, rings and DMA of FPGA i are those of slot xs.slot[i] */
  struct board b[XS_MAX_FPGAS];
  uint64_t rereads;             /* of the times before the last reset */
  int refused;                  /* xs.register_errors at the last reset: it never goes back to 0 */
  uint32_t before[XS_MAX_FPGAS];        /* the errors that the last reset has found in the CL */
  int on;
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
static int peek(fnx_cl *c, uint32_t f, uint32_t offset, uint32_t *v, char *err) {
  return aws_peek(&c->b[f], offset, v) ? fail(err, FNXRT_EBACKEND, "FPGA %u (slot %d): register %#x cannot be read", f, c->xs.slot[f], offset) : 0;
}
static int write_and_look(fnx_cl *c, uint32_t f, uint32_t offset, uint32_t v, uint32_t wanted, char *err) {
  uint32_t got = 0;
  TRY(poke(c, f, offset, v, err));
  TRY(peek(c, f, offset, &got, err));
  return got == wanted ? 0 : fail(err, FNXRT_EMACHINE, "FPGA %u (slot %d): register %#x is %#x after writing %#x", f, c->xs.slot[f], offset, got, v);
}

/* ---- words ---- */
static int is_direct(uint32_t a) { return a - V4_MACHINE(V4_Z_REG, 0) < DIRECT; }
static uint32_t direct(uint32_t a) { return V4_CL_DIRECT + 4 * (a - V4_MACHINE(V4_Z_REG, 0)); }

static int write_one(fnx_cl *c, uint32_t f, uint32_t a, uint64_t d, char *err) {
  if (is_direct(a) && !(d >> 32)) return poke(c, f, direct(a), (uint32_t)d, err);
  TRY(poke(c, f, V4_CL_ADDRESS, a, err));
  TRY(poke(c, f, V4_CL_WRITE_LOW, (uint32_t)d, err));
  TRY(poke(c, f, V4_CL_WRITE_HIGH, (uint32_t)(d >> 32), err));
  return poke(c, f, V4_CL_COMMAND, V4_CL_WRITE, err);
}
static int read_one(fnx_cl *c, uint32_t f, uint32_t a, uint64_t *d, char *err) {
  uint32_t low = 0, high = 0;
  if (is_direct(a)) TRY(peek(c, f, direct(a), &low, err));
  else {
    TRY(poke(c, f, V4_CL_ADDRESS, a, err));
    TRY(poke(c, f, V4_CL_COMMAND, V4_CL_READ, err));
    TRY(peek(c, f, V4_CL_READ_LOW, &low, err));
    TRY(peek(c, f, V4_CL_READ_HIGH, &high, err));
  }
  *d = (uint64_t)high << 32 | low;
  return 0;
}
/* one call, then the words that have arrived are counted: nobody says that the driver comes back only when they are all there */
static int write_block(fnx_cl *c, uint32_t f, uint32_t a, const uint64_t *d, uint32_t n, char *err) {
  uint32_t before = 0, now = 0;
  uint64_t since;
  TRY(peek(c, f, V4_CL_WORDS, &before, err));
  if (aws_dma_write(&c->b[f], (uint64_t)a * V4_DMA_BYTES, d, (size_t)n * V4_DMA_BYTES))
    return fail(err, FNXRT_EBACKEND, "FPGA %u (slot %d): the DMA of %u words to %#x has failed", f, c->xs.slot[f], n, a);
  since = aws_now();
  for (;;) {
    TRY(peek(c, f, V4_CL_WORDS, &now, err));
    if (now - before == n) return 0;
    if (now - before > n || aws_now() - since > WRITES_LAND_NS)
      return fail(err, FNXRT_EMACHINE, "FPGA %u (slot %d): %u words written to %#x, %u have arrived", f, c->xs.slot[f], n, a, now - before);
    aws_relax();
  }
}

static int cl_write(void *x, uint32_t f, uint32_t a, const uint64_t *d, uint32_t n, char *err) {
  fnx_cl *c = x;
  if (n < FEW) for (uint32_t i = 0; i < n; i++) TRY(write_one(c, f, a + i, d[i], err));
  else for (uint32_t i = 0; i < n; i += MOST) TRY(write_block(c, f, a + i, d + i, n - i < MOST ? n - i : MOST, err));
  return 0;
}
static int cl_read(void *x, uint32_t f, uint32_t a, uint64_t *d, uint32_t n, char *err) {
  fnx_cl *c = x;
  if (n < FEW) for (uint32_t i = 0; i < n; i++) TRY(read_one(c, f, a + i, d + i, err));
  else
    for (uint32_t i = 0; i < n; i += MOST)
      if (aws_dma_read(&c->b[f], (uint64_t)(a + i) * V4_DMA_BYTES, d + i, (size_t)(n - i < MOST ? n - i : MOST) * V4_DMA_BYTES))
        return fail(err, FNXRT_EBACKEND, "FPGA %u (slot %d): the DMA from %#x has failed", f, c->xs.slot[f], a + i);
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
static int cl_check(void *x, char *err) {
  fnx_cl *c = x;
  TRY(host_error(c, err));
  if (c->xs.register_errors != c->refused) return fail(err, FNXRT_EBACKEND, "a register of the exchange cannot be reached");
  for (uint32_t f = 0; f < (uint32_t)c->xs.host.n; f++) {
    uint32_t cl = 0, exchange = 0;
    TRY(peek(c, f, V4_CL_ERRORS, &cl, err));
    TRY(peek(c, f, V4_CL_EXCHANGE + 4 * FNXS_R_ERRORS, &exchange, err));
    if (cl == UINT32_MAX) return fail(err, FNXRT_EMACHINE, "FPGA %u (slot %d) does not answer: load its AFI again", f, c->xs.slot[f]);
    if (cl | exchange)
      return fail(err, FNXRT_EMACHINE, "FPGA %u (slot %d): errors %#x of the CL (%#x before the last reset), %#x of the exchange", f, c->xs.slot[f], cl,
                  c->before[f], exchange);
  }
  return 0;
}

static int count_rereads(fnx_cl *c, uint64_t *n, char *err) {           /* since the last time that the exchange was turned on */
  *n = c->xs.host.rereads;
  for (uint32_t f = 0; f < (uint32_t)c->xs.host.n; f++) {
    uint32_t v = 0;
    TRY(peek(c, f, V4_CL_EXCHANGE + 4 * V4_X_REREADS, &v, err));
    if (v != UINT32_MAX) *n += v;               /* a card that does not answer has nothing to tell */
  }
  return 0;
}
static int cl_rereads(void *x, uint64_t *n, char *err) {
  fnx_cl *c = x;
  uint64_t now = 0;
  if (c->on) TRY(count_rereads(c, &now, err));
  *n = c->rereads + now;
  return 0;
}

/* ---- as just turned on ---- */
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
  uint64_t n = 0;
  if (c->on && !count_rereads(c, &n, err)) c->rereads += n;             /* turning on puts the counters back to 0 */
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
  if (fnxs_turn_on(h)) return fail(err, FNXRT_EMACHINE, "the exchange does not turn on");
  c->on = 1;
  return cl_check(c, err);
}

static uint64_t cl_now(void *x) { (void)x; return aws_now(); }
static void cl_relax(void *x) { (void)x; aws_relax(); }

/* ---- opening and closing ---- */
static int prepare(fnx_cl *c, char *err) {
  for (uint32_t f = 0; f < (uint32_t)c->xs.host.all; f++) {
    const char *wrong = aws_attach(&c->b[f], c->xs.slot[f]);
    uint32_t id = 0, version = 0;
    if (wrong) return fail(err, FNXRT_EBACKEND, "slot %d: %s", c->xs.slot[f], wrong);
    TRY(peek(c, f, V4_CL_ID, &id, err));
    TRY(peek(c, f, V4_CL_VERSION, &version, err));
    if (id != V4_CL_IDENTITY || version != V4_CL_VERSION_1)
      return fail(err, FNXRT_EBACKEND, "slot %d: identity %#x, version %u: it is not the CL of this program", c->xs.slot[f], id, version);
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
  uint64_t n = 0;
  int e = cl_rereads(c, &n, err);
  if (rereads) *rereads = n;
  if (xs_close(&c->xs)) e = fail(err, FNXRT_EMACHINE, "%s", c->xs.error);
  for (int f = 0; f < XS_MAX_FPGAS; f++) aws_detach(&c->b[f]);
  free(c);
  return e;
}
