/* The F2 machine, through the SDK of AWS (aws/aws-fpga, branch f2, commit c0671419) as it is. Root; one free huge page of 2 MiB. */
#define _GNU_SOURCE
#include "boards.h"
#include <fpga_dma_mem.h>
#include <fpga_mgmt.h>
#include <fpga_pci.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <x86intrin.h>

static pci_bar_handle_t ocl[8];
static int n_open;
static uint64_t va0, pa0, tsc0;
static double ns_per_tick;

static uint64_t ticks(void) { _mm_lfence(); uint64_t t = __rdtsc(); _mm_lfence(); return t; }
static uint64_t raw_ns(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC_RAW, &t); return (uint64_t)t.tv_sec * 1000000000ull + (uint64_t)t.tv_nsec; }

int bd_open(int boards) {
  if (boards < 1 || boards > 8 || fpga_mgmt_init()) return 1;
  for (n_open = 0; n_open < boards; n_open++)
    if (fpga_pci_attach(n_open, FPGA_APP_PF, APP_PF_BAR0, 0, &ocl[n_open])) { fprintf(stderr, "slot %d: no OCL\n", n_open); return 1; }
  uint64_t n0 = raw_ns(), t0 = ticks(), n1;
  while ((n1 = raw_ns()) - n0 < 200000000ull) ;
  tsc0 = ticks(); ns_per_tick = (double)(n1 - n0) / (double)(tsc0 - t0);
  return 0;
}
void bd_close(void) {
  while (n_open > 0) fpga_pci_detach(ocl[--n_open]);
  if (va0) fpga_dma_mem_unmap(&va0, PAGE_BYTES);
  fpga_mgmt_close();
}
const char *bd_name(void) { return "real"; }
int bd_write(int b, uint32_t off, uint32_t v) { return fpga_pci_poke(ocl[b], off, v); }
int bd_read(int b, uint32_t off, uint32_t *v) { return fpga_pci_peek(ocl[b], off, v); }
int bd_page(volatile uint8_t **va, uint64_t *pa) {
  if (fpga_dma_mem_map_huge(&va0, &pa0)) return 1;
  memset((void *)va0, 0, PAGE_BYTES);
  *va = (volatile uint8_t *)va0; *pa = pa0;
  return 0;
}
void bd_flush(volatile void *line) { _mm_clflush((const void *)line); _mm_mfence(); }
double bd_ns(void) { return (double)(int64_t)(ticks() - tsc0) * ns_per_tick; }
void bd_push(void) { _mm_mfence(); }
void bd_pause(void) { _mm_pause(); }
