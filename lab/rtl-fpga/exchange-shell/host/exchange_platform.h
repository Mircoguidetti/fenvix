/* Host side of the FPGA-to-FPGA exchange on an AWS F2 machine: finds the FPGAs, turns them off, prepares the memory of the rings and
 * fills in `struct fnxs_host` (../../scambio-pcim/host/fnxs_host.h), which does the rest.
 * Contract: docs/rtl-fpga/scambio-pcim/SCAMBIO.md, rules 7 and 8. Design: docs/rtl-fpga/exchange-shell/PIANO.md §2.
 *
 *   prepare_machine.sh                       once per boot, as root
 *   xs_open(&m, &config)                     every FPGA is off, the memory is ours
 *   reset every core that will be used       (the caller: that bit belongs to the CL)
 *   fnxs_accendi(&m.host)                    then load the cores, then fnxs_manda / fnxs_ricevi / ...
 *   xs_close(&m)                             every FPGA is off again
 *
 * To load an AFI again: xs_close BEFORE the load, even if it says -1, and xs_open after. The load can turn the bus master off and take the
 * PCI device away for a moment: the mapping of BAR0 made before it is dead, and touching it can kill the program.
 * The ring files are never deleted: an FPGA left on by a program that died goes on reading and writing them. To delete them, every
 * FPGA must be off.
 * xs_open closes fpga_mgmt when it is done: call fpga_mgmt_init again before using it, for example to load an AFI.
 * xs_open keeps in RAM, for good, every page the program has at that moment, untouched ones included: the AWS call that maps a ring does
 * mlockall(MCL_CURRENT). Call it before reserving a lot of memory.
 * Not thread safe: one thread at a time uses a `struct xs_machine`. It must not move in memory while it is open. */
#ifndef EXCHANGE_PLATFORM_H
#define EXCHANGE_PLATFORM_H
#include <stdint.h>
#include "../../scambio-pcim/host/fnxs_host.h"
#ifdef __cplusplus
extern "C" {
#endif

#define XS_REGISTERS 0x200u                 /* first exchange register in BAR0 (OCL), as in rtl/exchange_shell.sv */
#define XS_MAX_FPGAS 8
#define XS_PAGE (2u << 20)                  /* one huge page per reader: with a = 11 a zone fills it exactly */
#define XS_MAX_A 11                         /* above, a zone needs two pages, and they are not next to each other */
#define XS_RING_DIR "/run/fnx-rings"        /* hugetlbfs, mounted by prepare_machine.sh */
#define XS_LOCK_PATH "/run/fnx-exchange.lock"
#define XS_PCI_DIR "/sys/bus/pci/devices"

struct xs_config {
  int fpgas;                                /* how many FPGAs this program uses, 1-8: the first ones, in slot order */
  int machine_fpgas;                        /* how many the machine has; 0: not checked. An FPGA that fell off the PCI bus is not
                                               even listed, and only this number tells */
  int a;                                    /* log2 of the lines of a ring, 9-11; 0: 11 */
  const char *ring_dir, *lock_path, *pci_dir;   /* NULL: the defaults above */
};

struct xs_machine {
  struct fnxs_host host;                    /* host.n FPGAs in use; host.tutte FPGAs with the exchange, all turned off by xs_open */
  int slot[XS_MAX_FPGAS];                   /* AWS slot of each FPGA of `host` */
  int wanted_node[9], node[9];              /* NUMA node asked for and obtained, per reader (8: the host); -1: unknown, no preference */
  int register_errors;                      /* register accesses refused by the SDK since xs_open */
  char error[320];                          /* what went wrong, after a -1 */
  /* private */
  int bar[XS_MAX_FPGAS], lock_fd, ring_fd[9], attached;
  uint64_t va[9];
};

/* 0: every FPGA with the exchange is off, the ring files are mapped, the bus masters are on, `host` is ready for fnxs_accendi.
 * -1: see `error`; everything taken here has been released. No memory is touched before every FPGA is known to be off. */
int xs_open(struct xs_machine *m, const struct xs_config *config);

/* Turns every FPGA off and releases everything except the ring files. -1: an FPGA does not stop (its AFI must be loaded again);
 * the rest is released all the same, and the files keep its memory from being reused. */
int xs_close(struct xs_machine *m);

#ifdef __cplusplus
}
#endif
#endif
