/* See aws.h. Uses the AWS SDK (aws-fpga, branch f2, commit c0671419, sdk/userspace) as it is. */
#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif
#include <errno.h>
#include <fpga_dma.h>
#include <fpga_pci.h>
#include <time.h>
#include <unistd.h>
#include "aws.h"

const char *aws_attach(struct board *b, int slot) {
  if (fpga_pci_attach(slot, FPGA_APP_PF, APP_PF_BAR0, 0, &b->bar)) {
    b->bar = -1;
    return "cannot attach BAR0";
  }
  /* the number in /dev/xdma<N>_* is not always the slot: the SDK looks for it */
  b->to_card = fpga_dma_open_queue(FPGA_DMA_XDMA, slot, 0, false);
  b->from_card = fpga_dma_open_queue(FPGA_DMA_XDMA, slot, 0, true);
  return b->to_card < 0 || b->from_card < 0 ? "cannot open the DMA: is the xdma driver loaded?" : NULL;
}
void aws_detach(struct board *b) {
  if (b->bar >= 0) (void)fpga_pci_detach(b->bar);
  if (b->to_card >= 0) close(b->to_card);
  if (b->from_card >= 0) close(b->from_card);
  *b = NO_BOARD;
}

int aws_poke(const struct board *b, uint32_t offset, uint32_t v) { return fpga_pci_poke(b->bar, offset, v); }
int aws_peek(const struct board *b, uint32_t offset, uint32_t *v) { return fpga_pci_peek(b->bar, offset, v); }

/* the driver may move less than what it was asked for */
int aws_dma_write(const struct board *b, uint64_t address, const void *data, size_t bytes) {
  for (size_t done = 0; done < bytes;) {
    ssize_t n = pwrite(b->to_card, (const char *)data + done, bytes - done, (off_t)(address + done));
    if (n < 0 && errno == EINTR) continue;
    if (n <= 0) return -1;
    done += (size_t)n;
  }
  return 0;
}
int aws_dma_read(const struct board *b, uint64_t address, void *data, size_t bytes) {
  for (size_t done = 0; done < bytes;) {
    ssize_t n = pread(b->from_card, (char *)data + done, bytes - done, (off_t)(address + done));
    if (n < 0 && errno == EINTR) continue;
    if (n <= 0) return -1;
    done += (size_t)n;
  }
  return 0;
}

uint64_t aws_now(void) {
  struct timespec t;
  clock_gettime(CLOCK_MONOTONIC, &t);
  return (uint64_t)t.tv_sec * 1000000000u + (uint64_t)t.tv_nsec;
}
void aws_relax(void) { __builtin_ia32_pause(); }
