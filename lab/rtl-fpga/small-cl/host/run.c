/* The program of the machine with the real FPGA: recorded runs (record.py) replayed around it, for hours. Started by aws/payload.sh.
 *
 *   small_run memory DIR                     every word of the memories: marks that are all different, read back, then zeros
 *   small_run short DIR                      every recording, with every FPGA that can be the real one: 24 rounds each
 *   small_run long DIR                       the same from two run numbers, one before the 16 bits wrap and one before the top bit changes; then the recording that
 *                                            moves the rings the most until their position (24 bits) has wrapped; then few long calls, until --minutes
 * Options: --out DIR        results.jsonl (one line for each call), summary.txt, progress.txt (something every minute)
 *          --minutes N      it stops by itself after N minutes, whatever it is doing
 *          --reload CMD     a command that loads the AFI again, for an FPGA that is lost
 *          --only TEXT      the recordings with TEXT in their name
 *          --root DIR, --stall-us N, --positions N, --call-s N, --progress-s N     for the tests
 * Exit code: 0 all of it done and right; 1 something wrong; 2 nothing wrong, but it has been stopped before the end; 3 it could not begin.
 *
 * A round that fails is written with the registers of the circuit; then exchange off, cores reset, and on with the next recording: the outcome stays "FAILED". One
 * exception: everything right but error 6 of the exchange (a message read again for more than 2 ms), and this program has been still for more than 1 ms in that round. Then it is
 * the computer that has stopped, in a round in which a wrong message was waiting to be put right (contract, 5): counted, written, and done again up to 3 times.
 * SIGTERM: exchange off, summary, end. */
#define _GNU_SOURCE
#include <dirent.h>
#include <signal.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "board.h"
#include "shape.h"

enum { MOST_JOBS = 256, NAME = 512, SWEEP_ROUNDS = 64, SHORT_ROUNDS = REPLAY_TRIALS, MOST_FAILURES = 20, MOST_RETRIES = 3, MOST_RELOADS = 5, STILL_NS = 1000000, ERROR_STUCK = 1 << 6 };
struct job { char recording[NAME], words[NAME], name[128]; int real; double rounds_s, lines_round; };        /* the last two: as measured, 0 not yet */

static struct {
  const char *dir, *out, *root, *reload, *only;
  double minutes, call_s, progress_s;
  uint64_t stall_us, positions_wanted;
  uint64_t start_ns, end_ns, progress_ns;
  FILE *results, *progress;
  struct job job[MOST_JOBS];
  int jobs;
  struct small_board board;
  struct recording rec;
  struct words words;
  struct replay replay;
  int have_rec, have_words, have_replay, gave_up, broken;       /* broken: the machine cannot go on */
  const char *now_doing;
  uint64_t call_ns, trials_ns, first_round;            /* of this call: start; end of its 24 trials */
  uint64_t calls, rounds, lots, compared, positions, rereads, failures, disturbed, reloads, longest_ns;
  char first_failure[600];
} G;
static volatile sig_atomic_t told_to_stop;
static void on_term(int s) { (void)s; told_to_stop = 1; }

static void say(const char *format, ...) __attribute__((format(printf, 1, 2)));
static void say(const char *format, ...) {
  va_list v;
  va_start(v, format);
  vprintf(format, v);
  va_end(v);
  putchar('\n');
  fflush(stdout);
}
static double seconds(uint64_t since) { return (double)(aws_now() - since) / 1e9; }
static int must_stop(uint64_t now) { return told_to_stop || (G.end_ns && now >= G.end_ns); }

/* ------------------------------------------------------------------ what it leaves written */
static void quoted(FILE *f, const char *s) {
  putc('"', f);
  for (; *s; s++) putc(*s == '"' || *s == '\\' ? '\'' : (unsigned char)*s < ' ' ? ' ' : *s, f);
  putc('"', f);
}
static void progress(void) {
  if (!G.progress) return;
  fprintf(G.progress, "%.0f s, %s: %llu rounds right, %llu failures, %llu lines of the rings at most\n", seconds(G.start_ns), G.now_doing, (unsigned long long)(G.rounds + G.board.rounds - G.first_round),
          (unsigned long long)G.failures, (unsigned long long)G.positions);
  fflush(G.progress);
}
/* called by the board at every loop */
static int every_loop(void *ctx, uint64_t now) {
  (void)ctx;
  if (!G.trials_ns && G.board.rounds - G.first_round >= REPLAY_TRIALS) G.trials_ns = now;
  if (now - G.progress_ns >= (uint64_t)(G.progress_s * 1e9)) { G.progress_ns = now; progress(); }
  if (must_stop(now)) return G.gave_up = 1;
  return 0;
}
static int summary(const char *what, int complete) {
  char path[NAME + 32];
  const int code = G.failures || G.broken ? 1 : complete ? 0 : 2;
  const char *outcome = code == 0 ? "OK" : code == 1 ? "FAILED" : "STOPPED BEFORE THE END, nothing wrong";
  snprintf(path, sizeof path, "%s/summary.txt", G.out ? G.out : ".");
  FILE *f = G.out ? fopen(path, "a") : NULL;
  for (int i = 0; i < 2; i++) {
    FILE *o = i ? f : stdout;
    if (!o) continue;
    fprintf(o, "SMALL|%s|%s\n", what, outcome);
    fprintf(o, "SMALL|time|%.0f s|calls %llu|rounds right %llu\n", seconds(G.start_ns), (unsigned long long)G.calls, (unsigned long long)G.rounds);
    fprintf(o, "SMALL|compared|lots %llu|words of 16 bits %llu\n", (unsigned long long)G.lots, (unsigned long long)G.compared);
    fprintf(o, "SMALL|positions|%llu lines of a ring without turning off, %s 24 bits\n", (unsigned long long)G.positions, G.positions > 1u << 24 ? "more than" : "less than");
    fprintf(o, "SMALL|messages read again|%llu\n", (unsigned long long)G.rereads);
    fprintf(o, "SMALL|failures|%llu|%s\n", (unsigned long long)G.failures, G.first_failure);
    fprintf(o, "SMALL|disturbed by the computer|%llu|longest pause in a round %.3f ms\n", (unsigned long long)G.disturbed, (double)G.longest_ns / 1e6);
    fprintf(o, "SMALL|images loaded again|%llu\n", (unsigned long long)G.reloads);
    fflush(o);
  }
  if (f) fclose(f);
  return code;
}
static void failure(const char *text) {
  if (!G.failures++) snprintf(G.first_failure, sizeof G.first_failure, "%.590s", text);
  say("FAILURE: %s", text);
}

/* ------------------------------------------------------------------ the recordings */
static int by_name(const void *a, const void *b) { return strcmp(((const struct job *)a)->name, ((const struct job *)b)->name); }
/* Every file of words, with its recording. All of them are read here, before the FPGA is touched */
static int find_jobs(void) {
  const struct shape circuit = THE_SHAPE;
  DIR *d = opendir(G.dir);
  struct dirent *e;
  char error[400];
  int bad = 0;
  if (!d) { say("cannot open %s", G.dir); return -1; }
  while (!bad && (e = readdir(d))) {
    const size_t n = strlen(e->d_name);
    struct job *j = &G.job[G.jobs];
    if (n < 8 || n > 100 || strcmp(e->d_name + n - 5, ".fnxw") || (G.only && !strstr(e->d_name, G.only))) continue;
    if (G.jobs == MOST_JOBS || e->d_name[n - 7] != '.' || strlen(G.dir) + n + 2 > NAME) { say("%s: too many files, or a name that is not one of record.py", e->d_name); bad = 1; break; }
    *j = (struct job){.real = e->d_name[n - 6] - '0'};
    snprintf(j->name, sizeof j->name, "%.*s", (int)n - 5, e->d_name);
    snprintf(j->words, NAME, "%s/%s", G.dir, e->d_name);
    snprintf(j->recording, NAME, "%s/%.*s.fnxr", G.dir, (int)n - 7, e->d_name);
    struct words w;
    struct recording r;
    if (words_load(&w, j->words, j->recording, error, sizeof error)) { say("REFUSED: %s", error); bad = 1; break; }
    memset(&r, 0, sizeof r);
    if (recording_load(&r, j->recording, error, sizeof error)) { say("REFUSED: %s: %s", j->recording, error); bad = 1; }
    else if (r.h.fpgas != w.h.fpgas || (int)w.h.real != j->real) { say("REFUSED: %s: another number of FPGAs, or another real one, than its recording and its name", j->words); bad = 1; }
    uint32_t is = 0, wants = 0;
    const char *size = bad ? NULL : shape_misfit(&circuit, &w.h.shape, 0, &is, &wants);
    if (size) { say("REFUSED: %s: for a circuit with %s = %u, ours has %u: another shape", j->words, size, wants, is); bad = 1; }
    recording_free(&r);
    words_free(&w);
    G.jobs++;
  }
  closedir(d);
  if (!bad && !G.jobs) { say("no recordings in %s", G.dir); bad = 1; }
  qsort(G.job, (size_t)G.jobs, sizeof *G.job, by_name);
  return bad ? -1 : 0;
}

/* ------------------------------------------------------------------ the board */
static int let_go(void) {
  int bad = 0;
  if (G.have_replay) replay_close(&G.replay);
  G.have_replay = 0;
  if (board_close(&G.board)) { say("%s", G.board.error); bad = -1; }
  if (G.have_words) words_free(&G.words);
  if (G.have_rec) recording_free(&G.rec);
  G.have_words = G.have_rec = 0;
  return bad;
}
static int load_afi_again(void) {
  if (!G.reload || G.reloads >= MOST_RELOADS) return -1;
  G.reloads++;
  say("the AFI is loaded again: %s", G.reload);
  return system(G.reload) ? -1 : 0;
}
static int open_once(const struct job *j, char *why, size_t size) {
  struct mx_config c;
  char lock[NAME + 8];
  struct shape shape = THE_SHAPE;
  memset(&c, 0, sizeof c);
  c.xs.machine_fpgas = 1;
  c.participants = 2;
  if (G.root) {
    snprintf(lock, sizeof lock, "%s/lock", G.root);
    c.xs.ring_dir = c.xs.pci_dir = G.root;
    c.xs.lock_path = lock;
  }
  if (j) {
    if (recording_load(&G.rec, j->recording, why, size)) return -1;
    G.have_rec = 1;
    if (words_load(&G.words, j->words, j->recording, why, size)) return -1;
    G.have_words = 1;
    c.participants = (int)G.rec.h.fpgas;
    c.real = j->real;
  }
  if (board_open(&G.board, &c, &shape, THE_MHZ10)) { snprintf(why, size, "%s", G.board.error); return -1; }
  G.board.every_loop = every_loop;
  if (!j) return 0;
  if (board_words(&G.board, &G.words)) { snprintf(why, size, "%s", G.board.error); return -1; }
  if (replay_open(&G.replay, &G.rec, &G.board.m.peers, &G.board.m.host, j->real)) { snprintf(why, size, "%s", G.replay.error); return -1; }
  G.have_replay = 1;
  return 0;
}
/* once more after loading the AFI again: the image of an FPGA that was lost is not there any more. -1: the machine cannot go on */
static int open_board(const struct job *j) {
  char why[500] = "", text[700];
  for (int again = 0; again < 2; again++) {
    if (!open_once(j, why, sizeof why)) return 0;
    (void)let_go();
    snprintf(text, sizeof text, "%s: it does not open: %.500s", j ? j->name : "memory", why);
    failure(text);
    if (again || load_afi_again()) break;
  }
  G.broken = 1;
  return -1;
}

/* ------------------------------------------------------------------ a call of replay_many */
enum outcome { RIGHT, WRONG, DISTURBED, GIVEN_UP };
static enum outcome call(struct job *j, uint32_t rounds, uint16_t first_run) {
  struct small_board *s = &G.board;
  const struct replay_board b = board_for_replay(s);
  const uint64_t lots = G.replay.lots_checked, compared = G.replay.words_checked, before = replay_positions(&G.replay), again = replay_rereads(&G.replay);
  uint32_t regs[4] = {0, 0, 0, 0}, done;
  char error[900] = "";
  enum outcome o = RIGHT;
  G.now_doing = j->name;
  G.first_round = s->rounds;
  G.trials_ns = 0;
  G.call_ns = aws_now();
  G.gave_up = 0;
  s->error[0] = 0;
  s->most_ns = 0;
  done = replay_many(&G.replay, &b, rounds, first_run, G.stall_us);
  const double time = seconds(G.call_ns);
  if (done != rounds) {
    snprintf(error, sizeof error, "%s%s%s", G.replay.error, s->error[0] ? " | board: " : "", s->error);
    board_state(s, regs);
    /* error 6 must be the only thing wrong: the round has gone to its end, every lot and the state were right. A wrong value in the same round is never excused */
    static const char only_stuck[] = "errors 0x40 in register 4 of the real FPGA";
    const size_t all = strlen(G.replay.error), tail = sizeof only_stuck - 1;
    /* what the program has been told to do is not a failure, unless the circuit says something else is wrong */
    const int clean = regs[0] == ((uint32_t)THE_MHZ10 << 16 | 1) && !regs[1] && !regs[2];
    if (G.gave_up && clean && !regs[3]) o = GIVEN_UP;
    else if (clean && regs[3] == ERROR_STUCK && s->longest_ns > STILL_NS && G.replay.teller >= 0 && !s->error[0] && !strcmp(G.replay.error + (tail < all ? all - tail : 0), only_stuck)) o = DISTURBED;
    else o = WRONG;
  }
  if (s->most_ns > G.longest_ns) G.longest_ns = s->most_ns;
  const uint64_t position = replay_positions(&G.replay), rereads = replay_rereads(&G.replay) - again;
  if (done > REPLAY_TRIALS && G.trials_ns) {
    const double after = (double)(aws_now() - G.trials_ns) / 1e9;
    if (after > 0) j->rounds_s = (double)(done - REPLAY_TRIALS) / after;
  }
  if (done) j->lines_round = (double)(position - before) / done;
  G.calls++;
  G.rounds += done;
  G.first_round = s->rounds;
  G.lots += G.replay.lots_checked - lots;
  G.compared += G.replay.words_checked - compared;
  G.rereads += rereads;
  if (position > G.positions) G.positions = position;
  if (G.results) {
    static const char *const names[] = {"right", "WRONG", "disturbed", "stopped"};
    fprintf(G.results, "{\"recording\": ");
    quoted(G.results, j->name);
    fprintf(G.results, ", \"real\": %d, \"first_run\": %u, \"rounds\": %u, \"right\": %u, \"outcome\": \"%s\", \"seconds\": %.3f, \"lots\": %llu, \"words\": %llu, \"positions\": %llu, \"read_again\": %llu, "
            "\"longest_pause_ms\": %.3f, \"clock_0x34\": %u, \"cl_0x08\": %u, \"machine\": %u, \"exchange_4\": %u, \"error\": ", j->real, first_run, rounds, done, names[o], time,
            (unsigned long long)(G.replay.lots_checked - lots), (unsigned long long)(G.replay.words_checked - compared), (unsigned long long)position, (unsigned long long)rereads, (double)s->most_ns / 1e6,
            regs[0], regs[1], regs[2], regs[3]);
    quoted(G.results, error);
    fprintf(G.results, "}\n");
    fflush(G.results);
  }
  if (o == WRONG) {
    char text[1200];
    snprintf(text, sizeof text, "%s from run %u, after %u rounds right: %s; 0x34 %#x, 0x08 %#x, machine %#x, exchange %#x", j->name, first_run, done, error, regs[0], regs[1], regs[2], regs[3]);
    failure(text);
  }
  if (o == DISTURBED) { G.disturbed++; say("disturbed: %s, still for %.3f ms: %s", j->name, (double)s->longest_ns / 1e6, error); }
  progress();
  return o;
}
/* the same with what follows a round that has not ended: off, reset, on again. 0: go on with this recording; 1: with the next one; -1: the end */
static int whole_call(struct job *j, uint32_t rounds, uint16_t first_run) {
  for (int tries = 0;; tries++) {
    enum outcome o = call(j, rounds, first_run);
    if (o == RIGHT) return 0;
    if (o == GIVEN_UP) return -1;
    uint32_t regs[4];
    board_state(&G.board, regs);
    const int lost = regs[0] != ((uint32_t)THE_MHZ10 << 16 | 1);
    const int still_on = let_go();
    /* the computer may be excused for a round, the circuit never: this stays a failure whatever the round was */
    if (still_on) failure("the exchange does not stop");
    else if (lost && o == DISTURBED) failure("the FPGA has been lost after a round disturbed by the computer");
    if (still_on || lost) if (load_afi_again()) { G.broken = 1; say("the FPGA is lost and its AFI cannot be loaded again"); return -1; }
    if (G.failures >= MOST_FAILURES) { say("%d failures: enough", MOST_FAILURES); return -1; }
    if (o == WRONG) return 1;
    if (tries == MOST_RETRIES) { failure("the computer has disturbed the same call too many times"); return 1; }
    if (open_board(j)) return -1;
  }
}

/* ------------------------------------------------------------------ the three things it does */
/* 0, or -1 if it has not got to the end */
static int sweep(const uint16_t *first, int firsts, uint32_t rounds) {
  for (int i = 0; i < G.jobs; i++) {
    if (must_stop(aws_now()) || open_board(&G.job[i])) return -1;
    int r = 0;
    for (int k = 0; k < firsts && !r; k++) r = whole_call(&G.job[i], rounds, first[k]);
    if (let_go()) {
      failure("the exchange does not stop");
      if (load_afi_again()) { G.broken = 1; return -1; }
    }
    if (r < 0) return -1;
  }
  return 0;
}
static int long_call(struct job *j, double s, uint32_t least) {
  double rounds = s * (j->rounds_s > 0 ? j->rounds_s : 100);
  if (rounds < least) rounds = least;
  if (rounds < SWEEP_ROUNDS) rounds = SWEEP_ROUNDS;
  if (rounds > 4e9) rounds = 4e9;
  if (open_board(j)) return -1;
  const int r = whole_call(j, (uint32_t)rounds, 1);
  if (let_go()) {
    failure("the exchange does not stop");
    if (load_afi_again()) { G.broken = 1; return -1; }
  }
  return r;
}
static int long_run(void) {
  static const uint16_t first[2] = {65527, 32759};
  if (sweep(first, 2, SWEEP_ROUNDS)) return 0;
  /* the position in the rings must wrap: with those that need the least time, until one has done it (one of them may fail) */
  for (int n = 0; n < G.jobs && G.positions <= G.positions_wanted; n++) {
    struct job *best = NULL;
    for (int i = 0; i < G.jobs; i++) {
      struct job *j = &G.job[i];
      if (j->rounds_s > 0 && j->lines_round > 0 && (!best || j->rounds_s * j->lines_round > best->rounds_s * best->lines_round)) best = j;
    }
    if (!best) break;
    const uint32_t least = (uint32_t)(1.05 * (double)G.positions_wanted / best->lines_round) + 1;
    if (long_call(best, 0, least) < 0) return 0;
    if (G.positions <= G.positions_wanted) best->lines_round = 0;
  }
  const int complete = G.positions > G.positions_wanted;
  for (;;) {                                           /* the time that is left, in equal parts */
    const double left = G.end_ns ? (double)(int64_t)(G.end_ns - aws_now()) / 1e9 : 0;
    if (left < G.call_s) return complete;
    int n = (int)(left / G.call_s);
    if (n > G.jobs) n = G.jobs;
    for (int i = 0; i < n; i++) {
      const double now = (double)(int64_t)(G.end_ns - aws_now()) / 1e9;
      if (now < G.call_s / 2) return complete;
      if (long_call(&G.job[i], 0.95 * now / (n - i), 0) < 0) return complete;
    }
  }
}
static int memory(void) {
  if (open_board(NULL)) return 0;
  const int bad = board_memory_test(&G.board);
  if (bad) failure(G.board.error);
  else say("memory: every word right, %llu written, %llu read back", (unsigned long long)G.board.words_written, (unsigned long long)G.board.words_read_back);
  if (let_go()) failure("the exchange does not stop");
  return !bad;
}

static FILE *open_out(const char *name, const char *how) {
  char path[NAME + 32];
  snprintf(path, sizeof path, "%s/%s", G.out, name);
  return fopen(path, how);
}
int main(int argc, char **argv) {
  static const uint16_t before_the_wrap = 65527;
  struct sigaction a;
  G.call_s = 60;
  G.progress_s = 60;
  G.stall_us = 1000000;                                /* a circuit answers in microseconds: this is for a computer that stops */
  G.positions_wanted = 1u << 24;
  G.now_doing = "start";
  if (argc < 3 || (strcmp(argv[1], "memory") && strcmp(argv[1], "short") && strcmp(argv[1], "long"))) { say("small_run memory|short|long DIR [options]: see run.c"); return 3; }
  G.dir = argv[2];
  for (int i = 3; i < argc; i += 2) {
    const char *k = argv[i], *v = i + 1 < argc ? argv[i + 1] : NULL;
    char *end = NULL;
    if (!v) { say("%s wants a value", k); return 3; }
    const double number = strtod(v, &end);
    const int is_number = *v && !*end && number > 0;
    if (!strcmp(k, "--out")) G.out = v;
    else if (!strcmp(k, "--reload")) G.reload = v;
    else if (!strcmp(k, "--only")) G.only = v;
    else if (!strcmp(k, "--root")) G.root = v;
    else if (!strcmp(k, "--minutes") && is_number) G.minutes = number;
    else if (!strcmp(k, "--stall-us") && is_number) G.stall_us = (uint64_t)number;
    else if (!strcmp(k, "--positions") && is_number) G.positions_wanted = (uint64_t)number;
    else if (!strcmp(k, "--call-s") && is_number) G.call_s = number;
    else if (!strcmp(k, "--progress-s") && is_number) G.progress_s = number;
    else { say("%s %s: it is not one of the options", k, v); return 3; }
  }
  G.start_ns = G.progress_ns = aws_now();
  if (G.minutes > 0) G.end_ns = G.start_ns + (uint64_t)(G.minutes * 60e9);
  else if (!strcmp(argv[1], "long")) { say("long wants --minutes"); return 3; }
  if (G.out && (!(G.results = open_out("results.jsonl", "a")) || !(G.progress = open_out("progress.txt", "a")))) { say("cannot write in %s", G.out); return 3; }
  memset(&a, 0, sizeof a);
  a.sa_handler = on_term;
  sigaction(SIGTERM, &a, NULL);
  sigaction(SIGINT, &a, NULL);
  int complete;
  if (!strcmp(argv[1], "memory")) complete = memory();
  else {
    if (find_jobs()) return 3;
    say("%d recordings with their real FPGA, all with the right digests", G.jobs);
    complete = !strcmp(argv[1], "short") ? !sweep(&before_the_wrap, 1, SHORT_ROUNDS) : long_run();
  }
  if (let_go()) failure("the exchange does not stop");
  if (told_to_stop) complete = 0;                      /* its own --minutes is the end of a long run, a signal is not */
  const int code = summary(argv[1], complete);
  if (G.results) fclose(G.results);
  if (G.progress) fclose(G.progress);
  return code;
}
