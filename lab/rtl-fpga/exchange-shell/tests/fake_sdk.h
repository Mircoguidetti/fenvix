/* A machine with up to 8 FPGAs for host_test.c. The list of the FPGAs is made by the REAL fpga_pci_sysfs.c of AWS, reading a directory
 * that looks like /sys/bus/pci/devices; what is fake is the part that talks to the hardware: fpga_mgmt, BAR0, the physical addresses.
 * The state is in shared memory: the FPGAs outlive a host program that is killed. */
#ifndef FAKE_SDK_H
#define FAKE_SDK_H
#include <stdint.h>

enum { AFI_EXCHANGE, AFI_OTHER, AFI_MUTE };                    /* what is loaded: the exchange, something else, a CL that never answers */
struct fake_fpga {
  int afi, status, describe_error, never_stops, node;
  int bus;                                                     /* PCI bus: slots are sorted by it */
  int on;                                                      /* the exchange is running */
  int lost_bar;                                                /* the AFI was loaded again: the BAR0 mapped before is dead */
  uint32_t reg[128];
};
struct fake_machine {
  struct fake_fpga fpga[8];                                    /* in slot order */
  int n;                                                       /* FPGAs in the directory */
  char root[200];                                              /* the fake /sys/bus/pci/devices */
  /* faults to inject */
  int not_hugetlbfs, wrong_page, map_error, pa_zero, pa_skewed, config_read_only, peek_errors, interrupted_sleeps, no_mempolicy;
  /* what happened */
  char log[8192];                                              /* one word per event, separated by spaces */
  int mapped_while_on, bars_open, describes, describe_of_empty, unmapped_files, sleeps;
  int policy_mode; unsigned long policy_node_mask;
};
extern struct fake_machine *fake;

void fake_new(int n, const char *dir);                         /* n healthy FPGAs with the exchange, all off, memory and bus master bits off */
void fake_reload(int slot);                                    /* its AFI is loaded again */
unsigned fake_command(int slot);                               /* PCI command register */
void fake_set_command(int slot, unsigned v);
void fake_set_node(int slot, int node);
void fake_remove(int slot, int management_too);                /* the application function vanishes from the bus */
void fake_log(const char *format, ...);
#endif
