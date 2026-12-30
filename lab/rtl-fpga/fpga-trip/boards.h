/* What trip.c asks of the machine: one or more FPGAs with the public image of AWS (cl_dram_hbm_dma) and one huge page of host memory they all see.
 * Two versions: boards_real.c (SDK of AWS, on an F2 machine) and sim/boards_sim.cpp (the generator of AWS in Verilator, one for each FPGA, one fake memory). */
#ifndef BOARDS_H
#define BOARDS_H
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
#define PAGE_BYTES (2u * 1024 * 1024)
int bd_open(int boards);                                 /* slots 0..boards-1; 0 if all right */
void bd_close(void);
const char *bd_name(void);
int bd_write(int board, uint32_t off, uint32_t v);       /* a posted write: it comes back before the FPGA has seen it */
int bd_read(int board, uint32_t off, uint32_t *v);
int bd_page(volatile uint8_t **va, uint64_t *pa);
void bd_flush(volatile void *line);                      /* takes a 64-byte line out of the caches of the CPU */
double bd_ns(void);                                      /* clock of the host, in ns (never below 0), read after everything before it is done */
void bd_push(void);                                      /* the posted writes leave the CPU now */
void bd_pause(void);                                     /* one turn of a wait */
#ifdef __cplusplus
}
#endif
#endif
