/* A recorded run played again around one FPGA: the fakes and the host send what they sent then, and what the FPGA sends must be what it sent then,
 * word by word. Design: docs/rtl-fpga/f2-exchange-prep/PIANO.md §3.
 *
 * The recording holds the table of the lots (ISA v4 §5.1) and, for every Vcycle, the words of every lot that went from one participant to another.
 * A fake sends its lots of Vcycle k as soon as an FPGA with one Vcycle in flight (V = 1) could be there: it has the state lots of the real one up to
 * k - 2 and the stop lots up to k - 1 (ISA v4 §5.2: those of k - 1 it may still be waiting for), and a credit for each lot. So the lots of k may
 * find the real one still in k - 1. The lots between two fakes do not travel: the real one cannot see them. The host sends as the credits allow.
 *
 * replay_many plays the same recording as many times as one likes, each time with a new run number, and never turns the exchange off. The fakes
 * and the host answer at once, and an FPGA that does not wait when it should, or waits when it should not, would go by unseen: so in some rounds, the trials, one participant keeps its
 * credits, one (usually another) stops sending lots, and the first lots come before the start, until nothing moves any more. In twelve of the first
 * rounds a fake also sends one message that is not right yet (CRC, session or position), and puts it right when nothing moves: the real one must
 * read it again, so its register 22 is not 0 after them. Only at the beginning: a host that sleeps 1 ms in that moment gives error 6 (contract, 5).
 * In one trial out of three the fakes send each lot at the last moment and not at the first.
 * The places where the real one may not write (the bells and the rings of the others) are looked at too: on a real machine there is no referee of the bus.
 * tests/replay_tests.py `broken` and tests/circuit_faults.py break the real circuit in many ways and count what is seen. */
#ifndef REPLAY_H
#define REPLAY_H
#include "peers.h"
#ifdef __cplusplus
extern "C" {
#endif

/* ------------------------------------------------------------------ the recording */
enum { RECORDING_MAGIC = 0x52584E46, RECORDING_VERSION = 1 };                  /* "FNXR" */
struct rec_header { uint32_t magic, version, fpgas, copies, lots, vcycles, messages, words, mask, still_inputs; };        /* the file starts with it */
struct rec_lot { int32_t type, from, to, at_receiver, at_sender, entries; };   /* from, to: -1 the host. at_*: number of the lot in the table of that FPGA */
struct rec_message { uint32_t lot, k, word; };                                 /* k from 0; its words start at `word` */

struct recording {                             /* the file, in the same order: header, lots, messages (in the order of each pair), words of 16 bits */
  struct rec_header h;
  struct rec_lot *lot;
  struct rec_message *message;
  uint16_t *word;
  size_t bytes;                                /* memory it takes */
};
int recording_load(struct recording *r, const char *path, char *error, size_t size);      /* 0, or -1 and `error`. Every number is checked */
int recording_save(const struct recording *r, const char *path);
void recording_free(struct recording *r);

/* ------------------------------------------------------------------ one round */
enum {
  REPLAY_QUIET_US = 1000,                      /* after the last round nothing may arrive for this long */
  /* what is held back goes when nothing has moved for this long, and for this many loops: many times what a lot takes to go and its answer to come back */
  REPLAY_KEEP_US = 1250, REPLAY_KEEP_LOOPS = 20,
  REPLAY_WRONG_US = 1000,                      /* the same for a message that is not right yet; less than the 2 ms of error 6 */
  REPLAY_TRIALS = 24                           /* the first rounds are all trials, then one of every 64 */
};
struct replay {
  const struct recording *rec;
  struct peers *peers;
  struct fnxs_host *host;
  int real;
  unsigned slow[9];                            /* participant p does something once every slow[p] + 1 steps */
  int run_offset;                              /* only for the tests: the fakes use another run number */
  uint64_t lots_sent, lots_checked, words_checked;       /* from replay_open on */
  char error[400];
  /* private */
  uint16_t run;
  uint32_t vcycles;                            /* Vcycles in the messages: one more than the highest k */
  uint32_t turn[9];
  uint32_t *todo[9], todo_n[9], next[9];       /* the messages from p to the real one */
  uint32_t *want[9], *have[9], whole[9];       /* lots of the real one for p, per Vcycle; Vcycles that are complete */
  uint32_t *expected;                          /* [k * lots + lot] -> message + 1, of the real one; the top bit: arrived */
  int *in_flight;                              /* copies of each lot not yet given back */
  int keeper;                                  /* the participant that is keeping its credits, or -1; kept: the lots they are for */
  uint32_t *kept, kept_n;
  int late;                                    /* the participant that does not send its messages from number late_at on, or -1 */
  uint32_t late_at;
  int teller;                                  /* the fake that sends its message number wrong_at not right (`wrong_kind`, peers.h), or -1 */
  uint32_t wrong_at;
  int wrong_kind;
  unsigned wrong_bit;
  int wrong_credits;                           /* the wrong one is a message of credits alone: 1 to be asked for, 2 asked for */
  uint64_t moved[9][2];                        /* lines of the ring from p to the real one, and back, since the exchange is on (without the credits alone) */
  int last_moment;                             /* the fakes send their lots of k as late as an FPGA may: when they have those of the real one of k */
  uint8_t rung[9][8];                          /* [reader][place] of the bells: something has been written there */
  uint16_t session;                            /* of the last round */
  int next_keeper, next_late, next_teller;
  uint32_t stops[9];                           /* stop lots of the real one that p has */
  uint8_t stopped_by[9];                       /* p gets stop lots from the real one */
  int *for_fpga;                               /* [fpga * 65536 + number at the receiver] -> lot, only lots of the real one; -1 */
  int *from_fpga;                              /* [fpga * 65536 + number at the sender] -> lot, only lots for the real one; -1 */
};
int replay_open(struct replay *r, const struct recording *rec, struct peers *peers, struct fnxs_host *host, int real);     /* -1: see error */
void replay_close(struct replay *r);
void replay_begin(struct replay *r, uint16_t run);                             /* the transport must be empty, the cores loaded again */
/* One loop over all the participants; it never waits. 1: every lot has arrived, right, and every credit is back. 0: not yet. -1: see error. */
int replay_step(struct replay *r);
/* who is waiting for what, for a run that does not go on */
void replay_waiting(const struct replay *r, char *text, size_t size);
/* messages that the fakes and the host have read again because they were not all there yet, since the exchange is on (contract §7: to be written next to
 * a result). A few are normal; many, with every round right, are worth a look */
uint64_t replay_rereads(const struct replay *r);

/* How far the position in the rings has gone (24 bits, contract §2; it goes on from round to round): lines of the ring that has moved the least, among those
 * that the recording uses. A real run has tried the whole counter only when this is more than 1 << 24. */
uint64_t replay_positions(const struct replay *r);

/* ------------------------------------------------------------------ many rounds */
struct replay_board {                          /* what only the owner of the real FPGA can do. Each one returns 0, or -1 */
  void *ctx;
  int (*load)(void *ctx, uint16_t run);        /* the cores as at the start of the recording, with the run number BEFORE this one (ISA v4 §5.6): lots of
                                                * this run may come before `start`, and wait */
  int (*start)(void *ctx, uint16_t run);       /* start it, for the Vcycles and with the mask of the recording */
  int (*check)(void *ctx);                     /* after the round: the machine has stopped where it should, has counted its Vcycles (register 5), with the right state and no errors
                                                * of its own. The errors of the exchange (its register 4) are read here, after this */
  uint64_t (*now_us)(void *ctx);               /* called at every loop; ~0: the board has failed */
};
/* rounds times: load, start, replay until the end, check; run numbers first_run, first_run + 1... (16 bits, they wrap). Stops at the first thing wrong,
 * and when no lot nor credit moves for stall_us (much more than REPLAY_KEEP_US): `error` says in which round, and who was waiting. Returns the rounds that
 * went right. REPLAY_TRIALS rounds try every participant, late in the middle and late at the end: fewer are not a whole test. */
uint32_t replay_many(struct replay *r, const struct replay_board *board, uint32_t rounds, uint16_t first_run, uint64_t stall_us);

#ifdef __cplusplus
}
#endif
#endif
