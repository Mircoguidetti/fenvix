/* The real FPGA of a recorded run, for replay_many (f2-exchange-prep/host/replay.h): is it our circuit, load the words of words.h, start, look at the end.
 * The card is reached through aws.h of the host program (host-v4) and the exchange through mixed_platform.h; both as they are.
 *
 * What the shell of AWS hides, and what is done about it (docs/rtl-fpga/contratti/CL.md §2, as host-v4/src/cl.c does):
 *   an access that is not answered ends by itself: a write is lost, a read is all ones. Registers are written and read again; the words of the DMA are counted by
 *   the circuit (0x0C), and read back where they can be; a read of all ones is believed only the second time, with the identity in between
 *   if the clock of the cores is lost the DMA still says that all is well: 0x34 is read after every call of the DMA, and during the run
 * Not thread safe. */
#ifndef SMALL_CL_BOARD_H
#define SMALL_CL_BOARD_H
#include "../../f2-exchange-prep/host/mixed_platform.h"
#include "../../f2-exchange-prep/host/replay.h"
#include "from-host-v4/aws.h"
#include "words.h"
#ifdef __cplusplus
extern "C" {
#endif

struct small_board {
  struct mx_machine m;
  struct board b;
  const struct words *w;
  uint32_t mhz10;                          /* what 0x34 must say */
  int open, unanswered;                    /* unanswered: a register of the exchange that has not kept what was written in it */
  void (*write)(void *ctx, int fpga, unsigned reg, uint32_t v);      /* that of m */
  uint64_t rounds, words_written, words_read_back;
  uint32_t next_look;                      /* the piece of the load that is read back in the next round; all of them in the first after board_words */
  int look_at_all;
  uint64_t loop_ns, longest_ns, clock_ns;  /* last call of now_us; the longest time between two in this round: how long this program has been still; last look at 0x34 */
  uint64_t most_ns;                        /* the longest of the longest_ns since the caller has put it to 0 */
  int (*every_loop)(void *ctx, uint64_t now_ns);      /* called by now_us. Not 0: the round is given up */
  void *every_ctx;
  uint64_t *buffer;                        /* of one call of the DMA */
  char error[400];
};

/* A machine with one FPGA, slot 0, with our AFI loaded; every other participant is a fake. mhz10: frequency of the cores it must have, in tenths of MHz.
 * shape: of the circuit, every size as it is. 0, or -1 and `error`, with everything released. The cores have been reset and the exchange is on. */
int board_open(struct small_board *s, const struct mx_config *config, const struct shape *shape, uint32_t mhz10);
/* Turns the exchange off. -1: it does not stop; the AFI must be loaded again before anything else. */
int board_close(struct small_board *s);
/* the words of the runs from now on; -1: they are for another circuit, another FPGA or another number of FPGAs */
int board_words(struct small_board *s, const struct words *w);
/* Every word of every memory: a value that depends on core and address, read back; then all zeros. Only between runs */
int board_memory_test(struct small_board *s);
/* what replay_many wants; ctx is the small_board */
struct replay_board board_for_replay(struct small_board *s);
/* the errors of the circuit, for who writes down what has gone wrong: register 0x34, errors 0x08, errors of the machine, of the exchange */
void board_state(struct small_board *s, uint32_t out[4]);
#ifdef __cplusplus
}
#endif
#endif
