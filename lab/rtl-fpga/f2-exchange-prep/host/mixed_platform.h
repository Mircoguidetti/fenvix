/* An exchange between N FPGAs on a machine that has only one: that one is real, with the number one likes, and the other N - 1 are fakes
 * (peers.h). It gives a `struct fnxs_host` of N participants, so the host program does not see the difference.
 *
 *   prepare_machine.sh                       once per boot, as root (exchange-shell/host)
 *   mx_open(&m, &config)                     xs_open for the real FPGA, then one huge page for every fake
 *   reset the cores of the real one          (the caller, as with xs_open)
 *   fnxs_turn_on(&m.host)                    turns on the real one and the fakes; then load the cores, then replay.h
 *   mx_close(&m)                             the real one is off, then the memory is let go
 *
 * What xs_open says about reloading an AFI, the ring files that are never deleted and the memory it locks holds here too: exchange_platform.h.
 * Not thread safe; the struct must not move in memory while it is open. */
#ifndef MIXED_PLATFORM_H
#define MIXED_PLATFORM_H
#include "../../exchange-shell/host/exchange_platform.h"
#include "peers.h"
#ifdef __cplusplus
extern "C" {
#endif

struct mx_config {
  int participants;                            /* FPGAs of the exchange, the real one included: 2-8 */
  int real;                                    /* the number of the real one, 0 to participants - 1 */
  struct xs_config xs;                         /* `fpgas` is ignored: it is 1 */
};

struct mx_machine {
  struct fnxs_host host;                       /* what the host program uses: n = all = participants */
  struct peers peers;                          /* the fakes */
  struct xs_machine xs;                        /* the real one, participant 0 of ITS host, which is not to be used */
  int real;
  char error[400];                             /* what went wrong, after a -1 */
  /* private */
  int fake_fd[8];
  uint64_t fake_va[8];
};

/* 0: open. -1: see `error`; everything taken here has been released. The machine must have exactly one FPGA with the exchange loaded. */
int mx_open(struct mx_machine *m, const struct mx_config *config);
/* -1: the real FPGA does not stop (load its AFI again); the rest is released all the same. */
int mx_close(struct mx_machine *m);

#ifdef __cplusplus
}
#endif
#endif
