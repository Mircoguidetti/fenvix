/* mixed_platform.c, peers.c and replay.c on the fake machine of exchange-shell/tests (fake_sdk.h): one FPGA is listed, the others are fakes.
 * The fake SDK keeps only registers. Here the FPGA it lists also exchanges: `board` is another model of an exchange, which takes its addresses from
 * the registers written through the SDK, with a toy machine on it that sends its lots of Vcycle k when it has all those of k - 1.
 * Built with ASan and UBSan.     platform_test <empty directory> [case name]      one line per case; exit code 1 if one fails */
#include "fake_sdk.h"
#include "mixed_platform.h"
#include "replay.h"

#include <dirent.h>
#include <signal.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/wait.h>

static char base[200], dir[300], rings[400], lock[400];
static int bad, bad_here, files_before;
static struct mx_machine m;
static struct replay rep;

#define CHECK(x) do { if (!(x)) { printf("  FAILED %s:%d: %s   [error: %s] [replay: %s] [log: %s]\n", __func__, __LINE__, #x, m.error, rep.error, fake->log); bad_here++; } } while (0)

static struct mx_config config(int participants, int real) {
  return (struct mx_config){.participants = participants, .real = real, .xs = {.ring_dir = rings, .lock_path = lock, .pci_dir = fake->root}};
}
static int opens(struct mx_config c) { fake->log[0] = 0; return mx_open(&m, &c); }
static int open_files(void) {
  int n = 0;
  DIR *d = opendir("/proc/self/fd");
  if (!d) exit(2);
  while (readdir(d)) n++;
  closedir(d);
  return n;
}
static void check_released(void) {
  CHECK(fake->bars_open == 0 && open_files() == files_before);
  for (int i = 0; i < 8; i++) CHECK(m.fake_fd[i] == -1 && m.fake_va[i] == 0);
  for (int i = 0; i < 9; i++) CHECK(!m.host.virt[i]);
  CHECK(fnxs_turn_on(&m.host) == -1);
}
static void expect_error(struct mx_config c, const char *words) {
  CHECK(opens(c) == -1);
  CHECK(strstr(m.error, words) != NULL);
  check_released();
}

/* fpga_dma_mem_map with an error where the test wants it, and fpga_dma_mem_unmap that looks if the real FPGA is still on (linked with --wrap) */
static int map_calls, map_fail_at, map_same_at, map_zero_at, unmapped_on;
int __real_fpga_dma_mem_unmap(uint64_t *va, size_t size);
int __wrap_fpga_dma_mem_unmap(uint64_t *va, size_t size);
int __wrap_fpga_dma_mem_unmap(uint64_t *va, size_t size) { unmapped_on += fake->fpga[0].on; return __real_fpga_dma_mem_unmap(va, size); }
int __real_fpga_dma_mem_map(int fd, size_t size, uint64_t *va, uint64_t *pa);
int __wrap_fpga_dma_mem_map(int fd, size_t size, uint64_t *va, uint64_t *pa);
int __wrap_fpga_dma_mem_map(int fd, size_t size, uint64_t *va, uint64_t *pa) {
  static uint64_t before;
  if (++map_calls == map_fail_at) return 7;
  int r = __real_fpga_dma_mem_map(fd, size, va, pa);
  if (map_calls == map_same_at) *pa = before;
  if (map_calls == map_zero_at) *pa = 0;
  before = *pa;
  return r;
}

/* ------------------------------------------------------------------ a recording made up here: every pair, every Vcycle */
enum { VCYCLES = 30, COPIES = 2 };
static struct recording rec;
static char recorded[500], why[400];
static uint16_t value(uint32_t lot, uint32_t k, uint32_t i) { return (uint16_t)((lot * 40503u + k * 30011u + i * 257u) ^ (k << 3)); }
static void make_recording(int n, const char *path) {
  static struct rec_lot lot[200];
  static struct rec_message message[200 * VCYCLES];
  static uint16_t word[2000000];
  int seat_in[9] = {0}, seat_out[9] = {0};
  struct recording r = {.h = {RECORDING_MAGIC, RECORDING_VERSION, (uint32_t)n, COPIES, 0, VCYCLES, 0, 0, 0, 0}, .lot = lot, .message = message, .word = word};
  for (int s = 0; s <= n; s++) for (int d = 0; d <= n; d++) if (s != d) for (int j = 0; j < 1 + (s + d) % 2; j++) {
    int from = s == n ? -1 : s, to = d == n ? -1 : d;
    lot[r.h.lots++] = (struct rec_lot){0, from, to, to < 0 ? -1 : 900 - seat_in[d]++, from < 0 ? -1 : 300 + seat_out[s]++, 1 + (s * 37 + d * 11 + j * 90) % 200};
  }
  for (uint32_t k = 0; k < VCYCLES; k++) for (uint32_t i = 0; i < r.h.lots; i++) {
    message[r.h.messages++] = (struct rec_message){i, k, r.h.words};
    for (int e = 0; e < lot[i].entries; e++) word[r.h.words++] = value(i, k, (uint32_t)e);
  }
  CHECK(recording_save(&r, path) == 0);
}
static void load_recording(int n) {
  snprintf(recorded, sizeof recorded, "%s/test.fnxr", dir);
  make_recording(n, recorded);
  CHECK(recording_load(&rec, recorded, why, sizeof why) == 0);
}

/* ------------------------------------------------------------------ the FPGA that the SDK lists: its exchange and a toy machine */
static struct toy {
  struct peers board;
  int real, running, in_flight[200];
  uint16_t run, loaded;                        /* the run under way; the one it has been loaded for: its lots may come before the start */
  uint32_t k, sent, early[200][VCYCLES];       /* Vcycle under way; the lots of k up to this one have gone; arrivals */
  int owed[200], steps;                        /* credits are given back once every 7 steps: a sender with too many copies in flight is seen */
  enum { GOOD, WRONG_RUN, ONE_MORE_LOT, LOST_CREDIT, WRONG_BELL, NO_CREDITS, BROKEN_MESSAGE, ODD_HEADER, WAITS_TOO_LONG, OVER_BELL, OVER_RING, OVER_NOBODY, SWAPPED, ERRORS_LEFT } wrong;         /* what a broken FPGA would do */
  uint32_t came_ahead;                         /* lots of k from a fake that had not had all those of k - 1 */
  int ahead;                                   /* it does not wait for the others: only the credits hold it back */
  uint64_t us;
} toy;
static int toy_lot(int arrival, int other, int number) {
  for (uint32_t i = 0; i < rec.h.lots; i++) {
    const struct rec_lot *l = &rec.lot[i];
    int from = l->from < 0 ? 8 : l->from, to = l->to < 0 ? 8 : l->to;
    if (arrival ? to == toy.real && from == other && l->at_receiver == number : from == toy.real && to == other && l->at_sender == number) return (int)i;
  }
  return -1;
}
static void toy_exchange(void) {               /* what the SDK did to the registers since the last time */
  struct fake_fpga *f = &fake->fpga[0];
  int on = toy.board.fpga[toy.real].reg[FNXS_R_COMMAND] & 1;
  if (f->on && !on) {
    peers_init(&toy.board);
    peers_add(&toy.board, toy.real);
    for (int i = 0; i < 9; i++) if (m.host.virt[i]) peers_region(&toy.board, m.host.phys[i], m.host.virt[i], XS_PAGE);
    for (unsigned r = 5; r < 128; r++) peers_write(&toy.board, toy.real, r, f->reg[r]);
    peers_write(&toy.board, toy.real, FNXS_R_COMMAND, 1);
    CHECK(toy.board.bad_address == 0 && peers_read(&toy.board, toy.real, FNXS_R_COMMAND) == 1);
  } else if (!f->on && on) peers_write(&toy.board, toy.real, FNXS_R_COMMAND, 0);
}
static void toy_step(void) {
  static struct fnxs_lot l;
  uint16_t number;
  toy_exchange();
  for (int p = 0; p < 9; p++) {
    while (peers_receive(&toy.board, toy.real, p, &l)) {
      int i = toy_lot(1, p, l.lot);
      CHECK(i >= 0 && l.k < VCYCLES);
      if (i < 0 || l.k >= VCYCLES) return;
      if (l.run == toy.loaded) {
        for (int e = 0; e < rec.lot[i].entries; e++) {
          uint16_t v;
          memcpy(&v, l.d + 2 * e, 2);
          if (v != value((uint32_t)i, l.k, (uint32_t)e)) { toy.running = 0; return; }                  /* a wrong value: this machine goes no further */
        }
        toy.early[i][l.k]++;
        int before = 0;                        /* it has not yet had every lot of this one of k - 1 */
        for (uint32_t j = 0; j < rec.h.lots; j++) before |= rec.lot[j].from == toy.real && rec.lot[j].to == p && l.k > toy.k + (j < toy.sent);
        toy.came_ahead += before != 0;
      }
      CHECK(++toy.owed[i] <= COPIES);
    }
    while (peers_take_credit(&toy.board, toy.real, p, &number)) { int i = toy_lot(0, p, number); CHECK(i >= 0); if (i >= 0) toy.in_flight[i]--; }
  }
  if (toy.steps++ % 7 == 0) for (uint32_t i = 0; i < rec.h.lots; i++) for (; toy.owed[i]; toy.owed[i]--) {
    if (toy.wrong == LOST_CREDIT && toy.k == VCYCLES) { toy.wrong = GOOD; continue; }
    peers_give_back(&toy.board, toy.real, rec.lot[i].from < 0 ? 8 : rec.lot[i].from, (uint16_t)(rec.lot[i].from < 0 ? (int)i : rec.lot[i].at_sender));
  }
  while (toy.running && toy.k < VCYCLES) {
    static uint8_t d[FNXS_MAX_LINES * 64];
    int complete = 1;
    for (uint32_t i = 0; i < rec.h.lots; i++) if (rec.lot[i].to == toy.real) complete &= toy.ahead || toy.k == 0 || toy.early[i][toy.k - 1] == 1;
    for (uint32_t i = 0; toy.wrong == WAITS_TOO_LONG && i < rec.h.lots; i++) if (rec.lot[i].to == toy.real && rec.lot[i].from >= 0) complete &= toy.early[i][toy.k] == 1;
    if (!complete) break;
    uint32_t k = toy.wrong == SWAPPED ? toy.k ^ 1 : toy.k;                     /* the copy of k + 1 before that of k */
    for (; toy.sent < rec.h.lots; toy.sent++) {
      const struct rec_lot *t = &rec.lot[toy.sent];
      if (t->from != toy.real) continue;
      for (int e = 0; e < t->entries; e++) { uint16_t v = value(toy.sent, k, (uint32_t)e); memcpy(d + 2 * e, &v, 2); }
      if ((toy.in_flight[toy.sent] >= COPIES && toy.wrong != NO_CREDITS) || peers_send(&toy.board, toy.real, t->to < 0 ? 8 : t->to, (uint16_t)(t->to < 0 ? (int)toy.sent : t->at_receiver), (uint16_t)(toy.run + (toy.wrong == WRONG_RUN)), k, (unsigned)(t->entries + 31) / 32, d) != 1) break;
      toy.in_flight[toy.sent]++;
    }
    if (toy.sent < rec.h.lots) break;
    toy.sent = 0;
    toy.k++;
  }
  if (toy.wrong == OVER_BELL && toy.k == VCYCLES) memset(m.host.virt[1] + fnxs_bell_offset(m.host.a) + 16, 0, 8);          /* that of 2 for 1 */
  peers_flush(&toy.board, toy.real);
}
static int toy_load(void *c, uint16_t run) { (void)c; toy.loaded = run; toy.running = 0; toy.k = toy.sent = 0; memset(toy.early, 0, sizeof toy.early); return 0; }
static int toy_start(void *c, uint16_t run) { (void)c; toy.run = run; toy.running = 1; return 0; }
static int toy_check(void *c) {
  (void)c;
  if (toy.wrong == OVER_RING) m.host.virt[1][fnxs_ring_offset(m.host.a, 2) + 12345] = 1;                    /* the ring from 2 to 1 */
  if (toy.wrong == OVER_NOBODY) m.host.virt[toy.real][fnxs_ring_offset(m.host.a, 5) + 640] = 1;               /* there is no FPGA 5 */
  if (toy.wrong == ERRORS_LEFT) fake->fpga[0].reg[FNXS_R_ERRORS] = 0x5E;
  if (toy.wrong == ODD_HEADER) CHECK(peers_send(&toy.board, toy.real, 1, 5, 0, 0, 0, NULL) == 1);            /* credits only, and yet a lot */
  if (toy.wrong == BROKEN_MESSAGE) toy.board.fpga[toy.real].fault = (struct peer_fault){.kind = PEERS_BAD_CRC, .to = 1};
  if (toy.wrong == ONE_MORE_LOT || toy.wrong == BROKEN_MESSAGE) for (uint32_t i = 0; i < rec.h.lots; i++) if (rec.lot[i].from == toy.real && rec.lot[i].to >= 0) {
    static const uint8_t d[FNXS_MAX_LINES * 64];
    CHECK(peers_send(&toy.board, toy.real, rec.lot[i].to, (uint16_t)rec.lot[i].at_receiver, toy.run, VCYCLES - 1, (unsigned)(rec.lot[i].entries + 31) / 32, d) == 1);
    toy.wrong = GOOD;
    return 0;
  }
  for (int i = 0; i < 100; i++) toy_step();
  for (int i = 0; i < 200; i++) if (toy.in_flight[i]) return -1;
  return toy.k == VCYCLES ? 0 : -1;
}
static int clock_stops;                        /* the board fails when the clock is read this many times from now; 0: never */
static uint64_t toy_clock(void *c) { (void)c; toy_step(); if (clock_stops && --clock_stops == 0) return ~0ull; return toy.us += 3; }
static const struct replay_board board = {NULL, toy_load, toy_start, toy_check, toy_clock};

static void begin(int n, int real) {           /* open, on, ready to replay */
  memset(&toy, 0, sizeof toy);
  toy.real = real;
  CHECK(opens(config(n, real)) == 0);
  CHECK(fnxs_turn_on(&m.host) == 0);
  CHECK(replay_open(&rep, &rec, &m.peers, &m.host, real) == 0);
}
static void repair(void) { fake->fpga[0].reg[FNXS_R_ERRORS] = 0; memset(toy.in_flight, 0, sizeof toy.in_flight); memset(toy.owed, 0, sizeof toy.owed); toy.wrong = GOOD; }
static void end(void) { replay_close(&rep); CHECK(mx_close(&m) == 0); toy_exchange(); CHECK(!fake->fpga[0].on); check_released(); }

/* ------------------------------------------------------------------ the cases */
static void every_shape(void) {                /* 2-8 participants, each one in turn the real one: on, exchange, off */
  for (int n = 2; n <= 8; n++) {
    fake_new(1, dir);
    load_recording(n);
    for (int real = 0; real < n; real++) {
      begin(n, real);
      CHECK(m.host.n == n && m.host.all == n && m.host.a == 11 && fake->fpga[0].on);
      CHECK((fake->fpga[0].reg[5] & 7) == (unsigned)real);                      /* the number is written in the real one */
      for (int i = 0; i <= 8; i++) for (int j = 0; j < i; j++) if (m.host.virt[i] && m.host.virt[j]) CHECK(m.host.phys[i] != m.host.phys[j] && m.host.virt[i] != m.host.virt[j]);
      CHECK(replay_many(&rep, &board, 4, 65534, 100000) == 4);                  /* over the turn of the 16 bits */
      CHECK(rep.lots_checked > 0 && rep.lots_sent > 0);
      end();
    }
    recording_free(&rec);
  }
}
static void order(void) {                      /* the real one is off before any page is touched, and before it is let go */
  char path[500];
  fake_new(1, dir);
  CHECK(opens(config(4, 2)) == 0);
  CHECK(strstr(fake->log, "off:0") && strstr(fake->log, "map:0") && strstr(fake->log, "map:1"));
  CHECK(strstr(fake->log, "off:0") < strstr(fake->log, "map:0") && strstr(fake->log, "map:0") < strstr(fake->log, "map:1"));
  CHECK(fnxs_turn_on(&m.host) == 0);
  fake->unmapped_files = unmapped_on = 0;
  CHECK(mx_close(&m) == 0 && !fake->fpga[0].on && fake->unmapped_files == 5 && unmapped_on == 0);
  for (int i = 1; i <= 3; i++) { snprintf(path, sizeof path, "%s/fake-%d", rings, i); CHECK(access(path, F_OK) == 0); }                  /* never deleted */
  check_released();
}
static void smaller_rings(void) {
  fake_new(1, dir);
  load_recording(3);
  memset(&toy, 0, sizeof toy);
  toy.real = 1;
  struct mx_config c = config(3, 1);
  c.xs.a = 9;
  CHECK(opens(c) == 0 && m.host.a == 9 && fnxs_turn_on(&m.host) == 0 && replay_open(&rep, &rec, &m.peers, &m.host, 1) == 0);
  CHECK(replay_many(&rep, &board, 20, 1, 100000) == 20);                        /* the rings go round many times */
  end();
  recording_free(&rec);
}
static void refused(void) {
  static const struct { int n, real; } v[] = {{1, 0}, {9, 0}, {0, 0}, {3, 3}, {3, -1}};
  fake_new(1, dir);
  for (unsigned i = 0; i < sizeof v / sizeof *v; i++) expect_error(config(v[i].n, v[i].real), "bad configuration");
  fake->fpga[0].afi = AFI_OTHER;
  fake->fpga[0].reg[0] = 0;
  expect_error(config(3, 0), "1 FPGAs asked for, 0 have the exchange");
  fake_new(2, dir);
  expect_error(config(3, 0), "2 FPGAs have the exchange");                      /* not a machine with one: the other could be somebody's */
}
static void pages(void) {                      /* what can go wrong with the page of a fake */
  char path[500];
  fake_new(1, dir);
  snprintf(path, sizeof path, "%s/fake-2", rings);
  mkdir(path, 0700);
  expect_error(config(4, 0), "cannot open");
  rmdir(path);
  FILE *f = fopen(path, "w");
  CHECK(f && fwrite("x", 1, 1, f) == 1 && fclose(f) == 0);
  expect_error(config(4, 0), "1 bytes long, not one page");
  unlink(path);
  for (map_fail_at = 1; map_fail_at <= 5; map_fail_at++) { map_calls = 0; expect_error(config(4, 0), "cannot map"); }
  map_fail_at = 0; map_calls = 0; map_same_at = 4;
  expect_error(config(4, 0), "the same physical page");
  map_same_at = map_calls = 0; map_zero_at = 4;                                 /* only the page of a fake: xs_open has already accepted its own */
  expect_error(config(4, 0), "physical address 0x0 ");
  map_zero_at = 0;
  fake->pa_zero = 1; expect_error(config(4, 0), "physical address"); fake->pa_zero = 0;
  fake->not_hugetlbfs = 1; expect_error(config(4, 0), "hugetlbfs"); fake->not_hugetlbfs = 0;
  CHECK(opens(config(4, 0)) == 0 && mx_close(&m) == 0);
}
static void does_not_stop(void) {              /* the real one stays on: said, and everything here is let go; the files keep its memory */
  fake_new(1, dir);
  CHECK(opens(config(3, 1)) == 0 && fnxs_turn_on(&m.host) == 0);
  fake->fpga[0].never_stops = 1;
  CHECK(mx_close(&m) == -1 && strstr(m.error, "do not stop"));
  check_released();
  expect_error(config(3, 1), "do not stop");
  CHECK(!strstr(fake->log, "map"));            /* nobody touches the memory while it is on */
}
static void killed(void) {                     /* the program dies halfway: the FPGA is still on; the next one, with another number for it, starts well */
  int ready[2];
  char ok = 0;
  fake_new(1, dir);
  load_recording(5);
  if (pipe(ready)) exit(2);
  fflush(stdout);
  pid_t pid = fork();
  if (pid == 0) {
    begin(5, 3);
    toy_load(NULL, 7); replay_begin(&rep, 7); toy_start(NULL, 7);
    for (int i = 0; i < 40; i++) { if (replay_step(&rep) < 0) _exit(3); toy_step(); }
    ok = rep.lots_checked > 0 && !bad_here ? 'y' : 'n';
    if (write(ready[1], &ok, 1) != 1) _exit(2);
    pause();
    _exit(0);
  }
  close(ready[1]);
  if (read(ready[0], &ok, 1) != 1) ok = 'n';
  close(ready[0]);
  CHECK(ok == 'y');
  struct mx_config c = config(5, 3);
  CHECK(mx_open(&m, &c) == -1 && strstr(m.error, "another program") && fake->fpga[0].on);
  kill(pid, SIGKILL);
  waitpid(pid, NULL, 0);
  CHECK(fake->fpga[0].on);
  fake->bars_open = 0;
  fake->mapped_while_on = 0;
  begin(5, 1);
  CHECK(fake->mapped_while_on == 0 && m.host.session == 2);
  CHECK(replay_many(&rep, &board, 3, 7, 100000) == 3);                          /* the same run number as before: nothing of then is left */
  end();
  recording_free(&rec);
}
static void halfway(void) {                    /* turned off in the middle of a round, and on again */
  fake_new(1, dir);
  load_recording(4);
  begin(4, 2);
  for (int i = 0; i < 30; i++) {
    toy_load(NULL, 9); replay_begin(&rep, 9); toy_start(NULL, 9);
    for (int j = 0; j < i; j++) { CHECK(replay_step(&rep) >= 0); toy_step(); }
    end();
    begin(4, 2);
    CHECK(replay_many(&rep, &board, 1, 9, 100000) == 1);
  }
  end();
  recording_free(&rec);
}
static int refuse_run(void *c, uint16_t r) { (void)c; (void)r; return -1; }
static void faults(void) {
  static const int kind[] = {PEERS_BAD_CRC, PEERS_OLD_SESSION, PEERS_BELL_FIRST};
  fake_new(1, dir);
  load_recording(3);
  for (int i = 0; i < 3; i++) for (int repaired = 0; repaired < 2; repaired++) {
    begin(3, 0);
    CHECK(replay_many(&rep, &board, 2, 1, 100000) == 2);
    m.peers.fpga[2].fault = (struct peer_fault){.kind = kind[i], .repair_after = repaired ? 50 : 0};
    CHECK(replay_many(&rep, &board, 2, 3, 100000) == (repaired ? 2u : 0u));
    CHECK(m.peers.fpga[2].faults >= 1 && toy.board.fpga[0].reg[22] > 0);        /* it reread */
    if (!repaired) CHECK(strstr(rep.error, "nothing moves"));
    end();
  }
  begin(3, 0);                                 /* the first rounds have twelve wrong messages of their own, three of credits alone, and no other round has any */
  CHECK(replay_many(&rep, &board, 70, 1, 100000) == 70);
  CHECK(m.peers.fpga[1].faults + m.peers.fpga[2].faults == 12 && toy.board.fpga[0].reg[22] >= 12);
  CHECK(replay_positions(&rep) > 70 * VCYCLES && replay_positions(&rep) < 70 * VCYCLES * 40);
  CHECK(toy.came_ahead > 0);
  CHECK(fnxs_turn_off(&m.host) == 0);           /* off and on again, the replay still open */
  toy_exchange();
  CHECK(fnxs_turn_on(&m.host) == 0);
  CHECK(replay_many(&rep, &board, REPLAY_TRIALS, 1, 100000) == REPLAY_TRIALS);
  end();
  begin(3, 0);
  m.peers.fpga[1].fault = (struct peer_fault){.kind = PEERS_LOST_CREDIT};
  CHECK(replay_many(&rep, &board, 2, 1, 100000) < 2 && rep.error[0]);
  end();
  begin(3, 0);
  rep.slow[1] = 500;
  CHECK(replay_many(&rep, &board, 2, 1, 100000) == 2);
  end();
  begin(3, 0);
  rep.run_offset = 1;                          /* the toy machine throws away the lots of another run: it waits for ever */
  CHECK(replay_many(&rep, &board, 1, 1, 100000) == 0 && strstr(rep.error, "nothing moves"));
  end();
  static const struct { int kind; const char *words; } broken[] = {{WRONG_RUN, "has run 2, not 1"}, {ONE_MORE_LOT, "after the end: lot"}, {LOST_CREDIT, "nothing moves"}, {WRONG_BELL, "errors 0x20 in register 4"},
    {BROKEN_MESSAGE, "after the end: FPGA 1 cannot read"}, {ODD_HEADER, "not 0 where it should be"},
    {WAITS_TOO_LONG, "nothing moves"}, {OVER_BELL, "over a bell that is not its own: for FPGA 1, place 2"}, {OVER_RING, "in a ring that is not its own: for FPGA 1, place 2, line 192"},
    {OVER_NOBODY, "in a ring that is not its own: for FPGA 0, place 5, line 10"}, {SWAPPED, "arrived before that of Vcycle 0"}, {ERRORS_LEFT, "errors 0x5e in register 4 of the real FPGA"}};
  for (unsigned i = 0; i < sizeof broken / sizeof *broken; i++) {                /* the listed FPGA itself is broken, in the only round there is */
    begin(3, 0);
    toy.wrong = broken[i].kind;
    toy_exchange();
    if (toy.wrong == WRONG_BELL) toy.board.fpga[0].way[1].head += 9;           /* it says it has read lines that nobody has written */
    CHECK(replay_many(&rep, &board, 1, 1, 100000) == 0 && strstr(rep.error, broken[i].words));
    CHECK(broken[i].kind != BROKEN_MESSAGE || replay_rereads(&rep) > 10);
    struct replay_board no = board;            /* what went wrong now is said, not what went wrong before */
    no.load = refuse_run;
    CHECK(replay_many(&rep, &no, 1, 1, 100000) == 0 && strstr(rep.error, "load: see the board"));
    repair();
    CHECK(fnxs_turn_off(&m.host) == 0);        /* repaired, off and on: right again, whatever was left halfway */
    toy_exchange();
    CHECK(fnxs_turn_on(&m.host) == 0);
    CHECK(replay_many(&rep, &board, REPLAY_TRIALS, 1, 100000) == REPLAY_TRIALS);
    end();
  }
  for (int respects = 1; respects >= 0; respects--) for (int ahead = 0; ahead < 2; ahead++) for (int slow = 0; slow < 9; slow++) {      /* slow: 0, 1 (fakes), 8 (the host); 2: nobody */
    if (slow > 2 && slow < 8) continue;
    begin(3, 2);                               /* an FPGA that waits for the others, or that only the credits hold back */
    toy.ahead = ahead;
    toy.wrong = respects ? GOOD : NO_CREDITS;
    rep.slow[slow] = slow == 2 ? 0 : 60;
    uint32_t n = replay_many(&rep, &board, 5, 1, 100000);
    CHECK(respects ? n == 5 : n == 0 && strstr(rep.error, "copies without a credit"));
    repair();
    end();
  }
  for (uint32_t i = 0; i < rec.h.messages; i += 7) {                            /* one word of the recording changed: seen, whoever sent it */
    const struct rec_lot *t = &rec.lot[rec.message[i].lot];
    if (t->from != 0 && t->to != 0) continue;
    uint32_t w = rec.message[i].word + (uint32_t)t->entries - 1;
    begin(3, 0);
    rec.word[w] ^= 0x100;
    CHECK(replay_many(&rep, &board, 1, 1, 100000) == 0 && rep.error[0]);
    rec.word[w] ^= 0x100;
    end();
  }
  recording_free(&rec);
}
static int refuse(void *c) { (void)c; return -1; }
static void what_the_board_says(void) {        /* a board that cannot load, start or that is not right at the end */
  static const char *step[] = {"load", "start", "check"};
  fake_new(1, dir);
  load_recording(2);
  for (int i = 0; i < 3; i++) {
    struct replay_board b = board;
    if (i == 0) b.load = refuse_run; else if (i == 1) b.start = refuse_run; else b.check = refuse;
    begin(2, 0);
    CHECK(replay_many(&rep, &b, 1, 1, 100000) == 0 && strstr(rep.error, step[i]));
    end();
  }
  recording_free(&rec);
}
static void board_fails(void) {                /* at any moment, the wait after the last round too: said at once */
  int said = 0;
  fake_new(1, dir);
  load_recording(2);
  for (int at = 1; at < 2000; at += at < 5 ? 1 : 23) {
    begin(2, 0);
    clock_stops = at;
    uint32_t n = replay_many(&rep, &board, 1, 1, 100000);
    CHECK(clock_stops ? n == 1 : n == 0 && strstr(rep.error, "the board has failed"));
    said += strstr(rep.error, "after the end") != NULL;
    clock_stops = 0;
    repair();
    end();
  }
  CHECK(said > 3);
  recording_free(&rec);
}
static void broken_recordings(void) {          /* cut short, or with random bytes changed: refused, or replayed without going out of bounds */
  static uint8_t good[4000000], b[4000000];
  char path[500];
  int refused_n = 0, taken = 0;
  fake_new(1, dir);
  load_recording(3);
  recording_free(&rec);
  FILE *f = fopen(recorded, "rb");
  size_t n = f ? fread(good, 1, sizeof good, f) : 0;
  if (f) fclose(f);
  CHECK(n > 1000 && n < sizeof good);
  snprintf(path, sizeof path, "%s/broken.fnxr", dir);
  CHECK(recording_load(&rec, "/nowhere/x", why, sizeof why) == -1 && strstr(why, "cannot open"));
  CHECK(opens(config(3, 0)) == 0 && fnxs_turn_on(&m.host) == 0);
  srand(1);
  for (int i = 0; i < 1500; i++) {
    size_t size = n;
    memcpy(b, good, n);
    if (i < 300) size = i < 60 ? (size_t)i : (size_t)rand() % n;
    else for (int j = rand() % 3; j >= 0; j--) b[(size_t)rand() % (sizeof(struct rec_header) + (i % 2 ? 3000 : 0))] = (uint8_t)rand();
    f = fopen(path, "wb");
    if (!f || fwrite(b, 1, size, f) != size || fclose(f)) exit(2);
    if (recording_load(&rec, path, why, sizeof why)) { refused_n++; CHECK(why[0] && !rec.lot && !rec.message && !rec.word); continue; }
    CHECK(i >= 300);                           /* one cut short is never taken */
    taken++;
    if (rec.h.fpgas == 3 && replay_open(&rep, &rec, &m.peers, &m.host, 0) == 0) {
      replay_begin(&rep, 1);
      for (int j = 0; j < 3; j++) if (replay_step(&rep) < 0) break;
      replay_close(&rep);
    }
    recording_free(&rec);
  }
  printf("  broken recordings: %d refused, %d taken\n", refused_n, taken);
  CHECK(refused_n >= 300 && taken > 0);
  CHECK(mx_close(&m) == 0);
}
static void small_full_ring(void) {            /* many small lots to one fake, whose own way back is full: credits leave a few at a time, and it is no fault */
  enum { OUT = 40, IN = 2 };
  static struct rec_lot lot[OUT + IN];
  static struct rec_message message[(OUT + IN) * VCYCLES];
  static uint16_t word[VCYCLES * 32 * (OUT + IN * 255)];
  struct recording r = {.h = {RECORDING_MAGIC, RECORDING_VERSION, 2, COPIES, OUT + IN, VCYCLES, 0, 0, 0, 0}, .lot = lot, .message = message, .word = word};
  char path[500];
  fake_new(1, dir);
  for (int i = 0; i < OUT + IN; i++) lot[i] = i < OUT ? (struct rec_lot){0, 0, 1, 500 + i, 700 + i, 32} : (struct rec_lot){0, 1, 0, 100 + i, 200 + i, 255 * 32};
  for (uint32_t k = 0; k < VCYCLES; k++) for (uint32_t i = 0; i < OUT + IN; i++) {
    message[r.h.messages++] = (struct rec_message){i, k, r.h.words};
    for (int e = 0; e < lot[i].entries; e++) word[r.h.words++] = value(i, k, (uint32_t)e);
  }
  snprintf(path, sizeof path, "%s/full.fnxr", dir);
  CHECK(recording_save(&r, path) == 0 && recording_load(&rec, path, why, sizeof why) == 0);
  for (int respects = 1; respects >= 0; respects--) {
    struct mx_config c = config(2, 0);
    memset(&toy, 0, sizeof toy);
    c.xs.a = 9;
    toy.ahead = 1;
    toy.wrong = respects ? GOOD : NO_CREDITS;
    CHECK(opens(c) == 0 && fnxs_turn_on(&m.host) == 0 && replay_open(&rep, &rec, &m.peers, &m.host, 0) == 0);
    uint32_t n = replay_many(&rep, &board, 5, 1, 100000);
    CHECK(respects ? n == 5 : n == 0 && strstr(rep.error, "copies without a credit"));
    repair();
    end();
  }
  recording_free(&rec);
}
static void does_not_fit(void) {               /* replay_open says no when the recording and the exchange do not fit */
  fake_new(1, dir);
  load_recording(3);
  CHECK(opens(config(4, 0)) == 0 && replay_open(&rep, &rec, &m.peers, &m.host, 0) == -1 && rep.error[0]);
  CHECK(mx_close(&m) == 0 && opens(config(3, 0)) == 0 && replay_open(&rep, &rec, &m.peers, &m.host, 3) == -1);
  CHECK(replay_open(&rep, &rec, &m.peers, &m.host, 0) == 0);
  replay_begin(&rep, 1);                       /* not on: the first lot does not go, and it is said */
  CHECK(replay_step(&rep) == -1 && rep.error[0]);
  replay_close(&rep);
  CHECK(mx_close(&m) == 0);
  recording_free(&rec);
}

int main(int argc, char **argv) {
  static const struct { const char *name; void (*run)(void); } cases[] = {
#define CASE(x) {#x, x}
    CASE(every_shape), CASE(order), CASE(smaller_rings), CASE(refused), CASE(pages), CASE(does_not_stop), CASE(killed), CASE(halfway), CASE(faults),
    CASE(what_the_board_says), CASE(board_fails), CASE(broken_recordings), CASE(small_full_ring), CASE(does_not_fit)};
  if (argc < 2) { fprintf(stderr, "usage: platform_test <empty directory> [case]\n"); return 2; }
  snprintf(base, sizeof base, "%s", argv[1]);
  for (unsigned i = 0; i < sizeof cases / sizeof *cases; i++) {
    if (argc > 2 && strcmp(argv[2], cases[i].name)) continue;
    snprintf(dir, sizeof dir, "%s/%u", base, i);
    snprintf(rings, sizeof rings, "%s/rings", dir);
    snprintf(lock, sizeof lock, "%s/lock", dir);
    mkdir(dir, 0700);
    mkdir(rings, 0700);
    bad_here = 0;
    files_before = open_files();
    cases[i].run();
    printf("%s  platform: %s\n", bad_here ? "FAIL" : "ok  ", cases[i].name);
    fflush(stdout);
    bad += bad_here != 0;
  }
  return bad != 0;
}
