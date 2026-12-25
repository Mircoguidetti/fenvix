/* The port (fnx_port.h) towards the real CL: 1-8 FPGAs of an AWS F2 machine, loaded with the CL of the v4 core and the exchange.
 * Registers go through BAR0 (OCL), long blocks through the XDMA driver, batches and credits through the rings of the exchange.
 *
 * FPGA i of the port is the i-th slot that has the exchange, for the registers, the DMA and the rings alike. The machine must have been
 * prepared with exchange-shell/host/prepare_machine.sh. One thread at a time uses a fnx_cl. */
#ifndef FNX_CL_H
#define FNX_CL_H
#include "../../exchange-shell/host/exchange_platform.h"
#include "fnx_port.h"
#ifdef __cplusplus
extern "C" {
#endif

typedef struct fnx_cl fnx_cl;
/* Call it BEFORE reserving a lot of memory: xs_open keeps in RAM all that the process has at that moment. It turns every FPGA off, then on
 * again with cores and exchange clean, whoever has used them before. 0, or an error of fnx_rt.h with its text in `err` (FNX_TEXT bytes);
 * then *cl is NULL. */
int fnx_cl_open(fnx_cl **cl, const struct xs_config *config, char *err);
void fnx_cl_port(fnx_cl *cl, fnx_port *port);           /* the port is valid until fnx_cl_close */
/* Turns every FPGA off and releases everything, always. An error if an FPGA does not stop: its AFI must be loaded again before anything
 * else. `rereads`, if not NULL: the messages that were read again since the opening, to be written beside every result (SCAMBIO.md
 * §7), or FNX_REREADS_UNKNOWN (fnx_port.h) */
int fnx_cl_close(fnx_cl *cl, uint64_t *rereads, char *err);
#ifdef __cplusplus
}
#endif
#endif
