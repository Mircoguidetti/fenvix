/* See board.h. */
#include "board.h"
#include "shape.h"

#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "from-host-v4/fnx_v4_map.h"

enum {
  CLOCK = 0x34, CLOCK_UP = 1, CLOCK_LOST = 2,                /* CL.md §2: not in the map of host-v4 yet */
  MOST = V4_DMA_MOST / V4_DMA_BYTES,                         /* words in one call of the DMA */
  LOOKS = 8,                                                 /* at a register just written: if the shell lets a read overtake a write is not documented */
  UP_NS = 1000000, LAND_NS = 100000000, END_NS = 100000000,  /* the clock is there; words written have arrived; a run ends */
  CLOCK_EVERY_NS = 200000                                    /* 0x34, while a run goes on */
};

static int fail(struct small_board *s, const char *format, ...) __attribute__((format(printf, 2, 3)));
static int fail(struct small_board *s, const char *format, ...) {
  va_list v;
  va_start(v, format);
  vsnprintf(s->error, sizeof s->error, format, v);
  va_end(v);
  return -1;
}
#define TRY(x) do { if (x) return -1; } while (0)

/* ------------------------------------------------------------------ registers of the CL */
static int peek(struct small_board *s, uint32_t offset, uint32_t *v) {
  for (int again = 0;; again = 1) {
    uint32_t id = UINT32_MAX;
    int refused = aws_peek(&s->b, offset, v);
    if (!refused && *v == UINT32_MAX) refused = aws_peek(&s->b, V4_CL_ID, &id);
    if (refused) return fail(s, "register %#x cannot be read", offset);
    if (*v != UINT32_MAX || (again && id != UINT32_MAX)) return 0;
    if (id == UINT32_MAX) return fail(s, "the FPGA does not answer: load its AFI again");
  }
}
static int write_and_look(struct small_board *s, uint32_t offset, uint32_t v, uint32_t wanted) {
  uint32_t got = ~wanted;
  if (aws_poke(&s->b, offset, v)) return fail(s, "register %#x cannot be written", offset);
  for (int i = 0; i < LOOKS && got != wanted; i++) TRY(peek(s, offset, &got));
  return got == wanted ? 0 : fail(s, "register %#x is %#x after writing %#x", offset, got, v);
}
static int clock_is_there(struct small_board *s) {
  uint32_t v = 0;
  TRY(peek(s, CLOCK, &v));
  if (v == (s->mhz10 << 16 | CLOCK_UP)) return 0;
  if (v & CLOCK_LOST) return fail(s, "the clock of the cores has been lost (0x34 is %#x): nothing that was read is good; turn off and load the AFI again", v);
  return fail(s, "0x34 is %#x: the cores should be on, at %u.%u MHz", v, s->mhz10 / 10, s->mhz10 % 10);
}
static uint32_t direct(unsigned reg) { return V4_CL_DIRECT + 4 * reg; }

/* ------------------------------------------------------------------ words */
static int no_errors(struct small_board *s) {
  uint32_t e = 0;
  TRY(peek(s, V4_CL_ERRORS, &e));
  return e ? fail(s, "errors %#x of the CL (0x08)", e) : 0;
}
static int write_words(struct small_board *s, uint32_t address, const uint64_t *d, uint32_t n) {
  for (uint32_t i = 0; i < n; i += MOST) {
    const uint32_t k = n - i < MOST ? n - i : MOST;
    uint32_t before = 0, now = 0;
    TRY(peek(s, V4_CL_WORDS, &before));
    if (aws_dma_write(&s->b, (uint64_t)(address + i) * V4_DMA_BYTES, d + i, (size_t)k * V4_DMA_BYTES)) return fail(s, "the DMA of %u words to %#x has failed", k, address + i);
    TRY(clock_is_there(s));
    const uint64_t since = aws_now();
    for (;;) {
      const int late = aws_now() - since > LAND_NS;          /* before the count: this program may have been still in between */
      TRY(peek(s, V4_CL_WORDS, &now));
      if (now - before == k) break;
      if (late) return fail(s, "%u words written to %#x, %u have arrived", k, address + i, now - before);
      aws_relax();
    }
    s->words_written += k;
  }
  return 0;
}
static int read_words(struct small_board *s, uint32_t address, uint64_t *d, uint32_t n) {        /* n <= MOST */
  if (aws_dma_read(&s->b, (uint64_t)address * V4_DMA_BYTES, d, (size_t)n * V4_DMA_BYTES)) return fail(s, "the DMA of %u words from %#x has failed", n, address);
  TRY(clock_is_there(s));
  for (uint32_t i = 0; i < n; i++) if (d[i] == UINT64_MAX) return fail(s, "the FPGA does not answer to a read of %#x", address + i);      /* nothing in it holds 64 ones */
  return 0;
}
static int compare(struct small_board *s, const struct piece *q, const char *what) {
  for (uint32_t i = 0; i < q->count; i += MOST) {
    const uint32_t k = q->count - i < MOST ? q->count - i : MOST;
    TRY(read_words(s, q->address + i, s->buffer, k));
    for (uint32_t j = 0; j < k; j++)
      if (s->buffer[j] != q->d[i + j])
        return fail(s, "%s at %#x: 0x%llx, it should be 0x%llx", what, q->address + i + j, (unsigned long long)s->buffer[j], (unsigned long long)q->d[i + j]);
    s->words_read_back += k;
  }
  return 0;
}

/* ------------------------------------------------------------------ opening */
/* The registers of the exchange are written by fnxs_host.h, that does not look at them again: with an address that has been lost the FPGA would write anywhere
 * in the memory of the host. So those of the real one pass from here, and it is not turned on if one of them is not what it should be. */
static void write_exchange(void *ctx, int fpga, unsigned reg, uint32_t v) {
  struct mx_machine *m = ctx;
  struct small_board *s = (struct small_board *)(void *)m;                 /* m is its first member */
  if (fpga != m->real) { s->write(ctx, fpga, reg, v); return; }
  if (reg == FNXS_R_COMMAND && v && s->unanswered) return;
  s->write(ctx, fpga, reg, v);
  for (int i = 0; i < LOOKS; i++) if (m->host.p.read(ctx, fpga, reg) == v) return;
  s->unanswered++;
}

/* exact: it is that circuit; if not, the words are for it when nothing in it is too small */
static int same_circuit(struct small_board *s, const struct shape *want, int exact) {
  uint32_t id = 0, version = 0;
  uint64_t v[3];
  TRY(peek(s, V4_CL_ID, &id));
  TRY(peek(s, V4_CL_VERSION, &version));
  if (id != V4_CL_IDENTITY || version != V4_CL_VERSION_1) return fail(s, "identity %#x, version %u: it is not our AFI", id, version);
  const uint64_t since = aws_now();
  for (uint32_t c = 0;; aws_relax()) {
    const int late = aws_now() - since > UP_NS;
    TRY(peek(s, CLOCK, &c));
    if ((c & CLOCK_UP) || late) break;
  }
  TRY(clock_is_there(s));
  TRY(read_words(s, V4_MACHINE(V4_Z_REG, V4_R_SIZES), v, 3));
  const struct shape circuit = {.l = v[0] & 0xFF, .nx = v[0] >> 8 & 0xFF, .ny = v[0] >> 16 & 0xFF, .w = v[0] >> 24 & 0xFFFF, .cp = v[0] >> 40 & 0xFFFF,
                                .cn = v[1] & 0xFF, .nlot = v[1] >> 8 & 0xFF, .nag = v[1] >> 16 & 0xFFFF, .xf = v[1] >> 32 & 0xFFFF, .nrighe = (uint32_t)(v[1] >> 48),
                                .nrac = v[2] & 0xFFFF, .ncon = v[2] >> 16 & 0xFFFF, .p = v[2] >> 32 & 0xFFFF, .dt = v[2] >> 48 & 0xFF};
  if (exact && (v[2] >> 56) != THE_DP) return fail(s, "the circuit has DP = %u, it should be %u: another shape", (uint32_t)(v[2] >> 56), THE_DP);
  uint32_t is = 0, wants = 0;
  const char *size = shape_misfit(&circuit, want, exact, &is, &wants);
  if (size) return fail(s, "the circuit has %s = %u, it should be %u: another shape", size, is, wants);
  for (uint32_t c = 0; c < want->nx * want->ny; c++) {
    uint64_t has = 0;
    TRY(read_words(s, V4_CORE(c, V4_SP_CTL, V4_CTL_MEMORY), &has, 1));
    if (has < want->w) return fail(s, "core %u has %llu words of memory, %u are needed", c, (unsigned long long)has, want->w);
  }
  return 0;
}

static int turn_on(struct small_board *s) {
  TRY(write_and_look(s, V4_CL_RESET, 1, 1));
  TRY(write_and_look(s, V4_CL_RESET, 0, 0));
  TRY(write_and_look(s, V4_CL_ERRORS, V4_CL_ALL_ERRORS, 0));                /* they never go off by themselves */
  s->m.host.p.wait_us(s->m.host.p.ctx, 1000);
  s->unanswered = 0;
  const int bad = fnxs_turn_on(&s->m.host);
  if (s->unanswered) return fail(s, "%d registers of the exchange do not keep what is written in them: it has not been turned on", s->unanswered);
  if (bad) return fail(s, "the exchange does not turn on");
  return no_errors(s);
}

int board_open(struct small_board *s, const struct mx_config *config, const struct shape *shape, uint32_t mhz10) {
  const char *wrong;
  char first[sizeof s->error];
  memset(s, 0, sizeof *s);
  s->b = NO_BOARD;
  s->mhz10 = mhz10;
  if (!(s->buffer = malloc(MOST * V4_DMA_BYTES))) return fail(s, "no memory");
  if (mx_open(&s->m, config)) {
    (void)fail(s, "%s", s->m.error);
    free(s->buffer);
    s->buffer = NULL;
    return -1;
  }
  s->open = 1;
  s->write = s->m.host.p.write;
  s->m.host.p.write = write_exchange;
  wrong = aws_attach(&s->b, s->m.xs.slot[0]);
  if (wrong) (void)fail(s, "%s", wrong);
  if (!wrong && !same_circuit(s, shape, 1) && !turn_on(s)) return 0;
  memcpy(first, s->error, sizeof first);
  (void)board_close(s);
  memcpy(s->error, first, sizeof first);
  return -1;
}
int board_close(struct small_board *s) {
  int bad = 0;
  if (!s->open) return 0;
  if (mx_close(&s->m)) bad = fail(s, "%s", s->m.error);
  aws_detach(&s->b);
  free(s->buffer);
  s->buffer = NULL;
  s->open = 0;
  return bad;
}
int board_words(struct small_board *s, const struct words *w) {
  if ((int)w->h.fpgas != s->m.host.n || (int)w->h.real != s->m.real) return fail(s, "the words are for FPGA %u of %u, the real one is %d of %d", w->h.real, w->h.fpgas, s->m.real, s->m.host.n);
  TRY(same_circuit(s, &w->h.shape, 0));
  s->w = w;
  s->next_look = 0;
  s->look_at_all = 1;
  return 0;
}

/* ------------------------------------------------------------------ the memories */
/* 32,768 different values in a core, and other ones in another: two addresses that are the same place, or two cores, cannot both be right */
static uint64_t mark(uint32_t core, uint32_t a) { return (a * 40503u + core * 0x1357u + 1) & 0xFFFF; }
int board_memory_test(struct small_board *s) {
  uint64_t size[2], d[MOST];
  TRY(read_words(s, V4_MACHINE(V4_Z_REG, V4_R_SIZES), size, 2));
  const uint32_t cores = (uint32_t)(size[0] >> 8 & 0xFF) * (uint32_t)(size[0] >> 16 & 0xFF);
  for (int pass = 0; pass < 2; pass++) {                                    /* marks, then zeros */
    for (int read = 0; read < 2; read++)                                    /* all of them written before the first is read */
      for (uint32_t c = 0; c < cores; c++) {
        uint64_t words = 0;
        TRY(read_words(s, V4_CORE(c, V4_SP_CTL, V4_CTL_MEMORY), &words, 1));
        for (uint32_t a = 0; a < words; a += MOST) {
          const uint32_t k = words - a < MOST ? (uint32_t)words - a : MOST;
          for (uint32_t i = 0; i < k; i++) d[i] = pass ? 0 : mark(c, a + i);
          const struct piece q = {V4_CORE(c, V4_SP_MEM, a), k, 1, d};
          TRY(read ? compare(s, &q, "memory") : write_words(s, q.address, d, k));
        }
      }
  }
  return no_errors(s);
}

/* ------------------------------------------------------------------ a round */
static int load(void *ctx, uint16_t run) {
  struct small_board *s = ctx;
  const uint64_t before = (uint16_t)(run - 1);
  const struct words_header *h = &s->w->h;
  s->loop_ns = s->longest_ns = 0;
  for (uint32_t i = 0; i < h->loads; i++) TRY(write_words(s, s->w->load[i].address, s->w->load[i].d, s->w->load[i].count));
  TRY(write_words(s, h->run_address, &before, 1));
  /* before the lots come: they write in the cores */
  for (uint32_t i = 0, looked = 0; i < h->loads && (s->look_at_all || !looked); i++) {
    const struct piece *q = &s->w->load[s->look_at_all ? i : (s->next_look + i) % h->loads];
    if (!q->reads_back || (q->address <= h->run_address && h->run_address - q->address < q->count)) continue;
    TRY(compare(s, q, "the word read back"));
    if (!s->look_at_all) s->next_look = (s->next_look + i + 1) % h->loads;
    looked = 1;
  }
  s->look_at_all = 0;
  return no_errors(s);
}
static int start(void *ctx, uint16_t run) {
  struct small_board *s = ctx;
  TRY(write_and_look(s, direct(V4_R_N), s->w->h.vcycles, s->w->h.vcycles));
  TRY(write_and_look(s, direct(V4_R_MASK), s->w->h.mask, s->w->h.mask));
  TRY(write_and_look(s, direct(V4_R_HELD), 0, 0));
  return aws_poke(&s->b, direct(V4_R_START), run) ? fail(s, "the start cannot be written") : 0;       /* if it is lost nothing moves, and the replay says so */
}
/* every lot has arrived and every credit is back at the fakes: the machine must stop by itself, and get its own credits back */
static int check(void *ctx) {
  struct small_board *s = ctx;
  const struct words_header *h = &s->w->h;
  const uint64_t since = aws_now();
  uint32_t v = 0;
  for (;;) {
    const int late = aws_now() - since > END_NS;
    TRY(peek(s, direct(V4_R_STATE), &v));
    if (v == V4_STOPPED) break;
    if (late) return fail(s, "the machine does not stop: state %u", v);
    aws_relax();
  }
  while (h->departures) {
    const int late = aws_now() - since > END_NS;
    uint64_t on_their_way = 0;
    TRY(read_words(s, V4_MACHINE(V4_Z_DEPARTURES, 0), s->buffer, 2 * h->departures));
    for (uint32_t i = 0; i < h->departures; i++) on_their_way += s->buffer[2 * i];
    if (!on_their_way) break;
    if (late) return fail(s, "%llu credits have not come back to the machine", (unsigned long long)on_their_way);
  }
  TRY(peek(s, direct(V4_R_J), &v));
  if (v != h->until) return fail(s, "stopped at Vcycle %u, the model at %u", v, h->until);
  TRY(peek(s, direct(V4_R_ERRORS), &v));
  if (v) return fail(s, "errors %#x of the machine", v);
  for (uint32_t i = 0; i < h->states; i++) TRY(compare(s, &s->w->state[i], "state at the end"));
  s->rounds++;
  s->loop_ns = 0;                                      /* the time spent here is not a pause */
  return no_errors(s);
}
static uint64_t now_us(void *ctx) {
  struct small_board *s = ctx;
  aws_relax();
  const uint64_t now = aws_now();
  if (s->loop_ns && now - s->loop_ns > s->longest_ns) s->longest_ns = now - s->loop_ns;
  if (s->longest_ns > s->most_ns) s->most_ns = s->longest_ns;
  s->loop_ns = now;
  if (now - s->clock_ns >= CLOCK_EVERY_NS) {
    s->clock_ns = now;
    if (clock_is_there(s)) return ~0ull;
  }
  if (s->every_loop && s->every_loop(s->every_ctx, now)) return ~0ull;
  return now / 1000;
}
struct replay_board board_for_replay(struct small_board *s) { return (struct replay_board){s, load, start, check, now_us}; }

void board_state(struct small_board *s, uint32_t out[4]) {
  const uint32_t at[4] = {CLOCK, V4_CL_ERRORS, direct(V4_R_ERRORS), V4_CL_EXCHANGE + 4 * FNXS_R_ERRORS};
  for (int i = 0; i < 4; i++) if (!s->open || aws_peek(&s->b, at[i], &out[i])) out[i] = UINT32_MAX;
}
