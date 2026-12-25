/* FPGAs that are not there: a software model of the exchange of an FPGA (SCAMBIO.md §2-5), seen from outside. Each one has the 128 registers
 * and does what the module does on the memory of the host, so one real FPGA finds the other 1-7 that it expects.
 * Contract: docs/rtl-fpga/scambio-pcim/SCAMBIO.md. Design: docs/rtl-fpga/f2-exchange-prep/PIANO.md §3.
 *
 * A fake takes the addresses of its rings from its own registers and translates them with the regions given by peers_region, so a wrong
 * address written by the host program is seen here too. It decides nothing: the caller says what each fake sends (see replay.h).
 * Not modelled: the lots an FPGA sends to itself, error 6 (a reader that rereads for 2-3 ms: here `rereads` grows and the caller has the clock),
 * the buses. A fake that is told to turn off is stopped at once.
 * One thread; no function waits. Participants: 0-7 the FPGAs, 8 (FNXS_HOST) the host. */
#ifndef PEERS_H
#define PEERS_H
#include "../../scambio-pcim/host/fnxs_host.h"
#ifdef __cplusplus
extern "C" {
#endif

#define PEERS_CREDITS 1024u                    /* credits waiting, per pair and per direction; a power of 2 */
enum { PEERS_ERR_REFUSED = 1, PEERS_ERR_NOBODY = 8, PEERS_ERR_LOT = 16, PEERS_ERR_BELL = 32 };       /* register 4, as in the contract */

/* Faults, one at a time, on the next message (or credit) that this fake sends to `to`. For the tests, and for the first rounds of replay_many: a real
 * FPGA must not take a message that is not right yet. */
enum { PEERS_GOOD, PEERS_BAD_CRC, PEERS_OLD_SESSION, PEERS_BELL_FIRST, PEERS_LOST_CREDIT, PEERS_OLD_PLACE };           /* the last: of the lap before */
struct peer_fault {
  int kind, to;
  unsigned repair_after;                       /* the right lines are written after so many peers_flush, or by peers_repair; 0: never */
  int only_credits;                            /* wait for a message without a lot */
  unsigned flip;                               /* PEERS_BAD_CRC: the bit that is wrong. 0-31: of the CRC; from 32: of the last line, if there is one */
};

struct peer_way {                              /* between this fake and one participant */
  uint8_t *out, *in;                           /* the ring where it writes to it; the ring where it reads it */
  uint64_t *bell_out;                          /* its place in the bells of the other; the place of the other in its own */
  const uint64_t *bell_in;
  uint32_t tail, freed;                        /* lines written; lines that the other has read */
  uint32_t head, told, seen;                   /* lines read; what it has told; the tail of the other */
  uint16_t give[PEERS_CREDITS], got[PEERS_CREDITS];
  uint32_t give_w, give_r, got_w, got_r;
};

struct peer {
  int present;
  uint32_t reg[128];
  struct peer_way way[9];
  int bell_turn;
  struct peer_fault fault;
  struct { uint8_t *ring; int to; uint32_t pos, lines, wait; uint8_t d[(FNXS_MAX_LINES + 1) * 64]; } repair;              /* wait 0: nothing to repair */
  uint64_t faults;                             /* how many have been done */
  uint64_t odd;                                /* good messages with something else where the contract (2) wants 0: rule 3 does not refuse them */
};

struct peers {
  struct peer fpga[8];
  struct { uint64_t phys, bytes; uint8_t *virt; } region[9];
  int regions;
  uint32_t pos0;                               /* first position: not 0 only in the tests, as in fnxs_host.h */
  int bad_address;                             /* a register held an address outside the regions, or not aligned: that fake did not turn on */
};

void peers_init(struct peers *s);
/* memory where the rings and the bells may be; -1: no more room in the table */
int peers_region(struct peers *s, uint64_t phys, uint8_t *virt, uint64_t bytes);
void peers_add(struct peers *s, int fpga);                                     /* this number is a fake, off */

uint32_t peers_read(struct peers *s, int fpga, unsigned reg);
void peers_write(struct peers *s, int fpga, unsigned reg, uint32_t v);

/* A message from the fake `me`, with the credits it owes. 1 gone, 0 no room now, -1 never (off, nobody there, too many lines). */
int peers_send(struct peers *s, int me, int to, uint16_t lot, uint16_t run, uint32_t k, unsigned lines, const void *data);
/* The next good lot for `me` from `from`: 1 here it is, 0 none. */
int peers_receive(struct peers *s, int me, int from, struct fnxs_lot *l);
int peers_give_back(struct peers *s, int me, int to, uint16_t lot);            /* 0: too many waiting */
int peers_take_credit(struct peers *s, int me, int from, uint16_t *lot);       /* 0: none */
/* At every loop: the credits that found no lot to ride on, one repeated bell, the lines to repair. */
void peers_flush(struct peers *s, int me);
/* Writes now the right lines of a message sent wrong. -1: too late, the other had already taken it. 0: done, or nothing to repair. */
int peers_repair(struct peers *s, int me);
int peers_idle(const struct peers *s, int me);                                 /* no credits waiting to leave, nothing to repair */

#ifdef __cplusplus
}
#endif
#endif
