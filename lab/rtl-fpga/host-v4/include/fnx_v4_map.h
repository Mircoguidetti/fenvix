/* The register map of the v4 machine (core-v4/rtl/fnx4_macchina.sv, fnx4_core.sv) and of its CL (fnx4_cl.sv, fnxk_crossing.sv): the only place of
 * the host program with these numbers. tests/map.py tries every one of them on the simulated circuit. Phase 3 has a map of its own,
 * fnx_cl_mappa.h, which is another machine: neither includes the other. */
#ifndef FNX_V4_MAP_H
#define FNX_V4_MAP_H

/* ---- host port of an FPGA: a 32-bit address, 64-bit words ---- */
enum { V4_CORE_SHIFT = 20, V4_SPACE_SHIFT = 18, V4_ZONE_SHIFT = 28 };
#define V4_THE_MACHINE 0x80000000u                              /* not a core */
#define V4_CORE(core, space, place) ((uint32_t)(core) << V4_CORE_SHIFT | (uint32_t)(space) << V4_SPACE_SHIFT | (uint32_t)(place))
#define V4_MACHINE(zone, place) (V4_THE_MACHINE | (uint32_t)(zone) << V4_ZONE_SHIFT | (uint32_t)(place))
enum { V4_SP_REG = 0, V4_SP_MEM = 1, V4_SP_PROG = 2, V4_SP_CTL = 3 };
/* the control space of a core: the table of LUT at 0-31, then */
enum { V4_CTL_LENGTH = 32, V4_CTL_RD = 33, V4_CTL_MEMORY = 34, V4_CTL_MAILBOX = 8192 };       /* mailbox: + 2 * place + copy */
/* the lane is core number NX * NY: its registers in V4_SP_REG, its table where the others have it, then the lengths of its programs, one for each slot */
#define V4_LANE_WORD(slot, word, half) ((uint32_t)(slot) << 13 | (uint32_t)(word) << 1 | (uint32_t)(half))     /* in V4_SP_PROG; half 0: bits 63-0, 1: bits 71-64 */
enum { V4_CTL_LANE_LENGTHS = 32 };
enum { V4_Z_REG = 0, V4_Z_AGENDA = 1, V4_Z_COLLECT = 2, V4_Z_DELIVER = 3, V4_Z_ARRIVALS = 4, V4_Z_DEPARTURES = 5 };
/* collect and deliver: 4 words for each step; arrivals and departures: 2 for each batch, and 2 * batch of the departures reads the
 * copies on their way */
enum {
  V4_R_VCPL = 0, V4_R_START = 1, V4_R_STATE = 2, V4_R_ERRORS = 3, V4_R_CYCLE = 4, V4_R_J = 6, V4_R_N = 7, V4_R_MASK = 8, V4_R_RUN = 9,
  V4_R_HELD = 10, V4_R_HAS_STOP = 12, V4_R_NAGENDA = 13, V4_R_NCOLLECT = 14, V4_R_NSTATE = 15, V4_R_RND = 16, V4_R_Q = 17,
  V4_R_SIZES = 18,              /* and the two after it */
  V4_R_LANE = 21                /* latency, crossing and words for each slot of the lane; 0: there is none. The errors, V4_R_ERRORS, are written at 1 to clear them: v4_errors() has their names */
};
enum { V4_STOPPED = 0, V4_RUNNING = 2, V4_DRAINING = 3 };       /* V4_R_STATE; 1 is the preparation, 4 cycles that nobody sees from outside */

/* ---- what no register tells ---- */
#define V4_REGISTERS 2048u      /* registers of a core, */
#define V4_LANE_REGISTERS 4096u /* of the lane */
#define V4_LANE_SLOTS 8u        /* programs that run together; slot s writes in bank V4_LANE_PORTS + s */
#define V4_LANE_PORTS 8u        /* the first banks: one arrival for each at every cycle */
#define V4_LANE_BANK 256u
#define V4_NET 256u             /* the last ones written by the network */
#define V4_MAX_VCPL 65535u
#define V4_MAX_Q 4u             /* two bits for the number of a copy */
#define V4_MAX_BATCHES 64u      /* six bits for the number of a batch */
#define V4_MAX_ROWS 255u        /* of one batch */
#define V4_ROW 32u              /* 16-bit words in a row of 64 bytes */
#define V4_MAX_LANES 8u
#define V4_QUEUE_MARGIN 4u      /* cycles from a step of the collection to the free place in the queue of XSENDs, plus DT */
#define V4_BATCH_CYCLES 4u      /* cycles to choose a batch that has arrived and look at it */
#define V4_HOST 255u            /* the host, among the numbers of the FPGAs */

/* ---- registers of the CL, by byte, on BAR0 (OCL) ---- */
enum {
  V4_CL_ID = 0x00, V4_CL_VERSION = 0x04, V4_CL_ERRORS = 0x08, V4_CL_WORDS = 0x0C,             /* words: written by the DMA so far */
  V4_CL_CLOCK = 0x34,           /* of the cores: bit 0 it is there, bit 1 it has been lost, from 16 up its frequency; 0: a CL with one clock only */
  V4_CL_RESET = 0x30, V4_CL_DIRECT = 0x40, V4_CL_EXCHANGE = 0x200            /* direct: + 4 * register of the machine, 0-15 */
};
#define V4_CL_IDENTITY 0x464E5833u
#define V4_CL_VERSION_1 1u
#define V4_CL_ALL_ERRORS 0x1Fu
#define V4_CL_NO_CLOCK 0xBAADC1DFu      /* every register below the exchange, but V4_CL_CLOCK, while the cores have no clock */
enum { V4_CLOCK_THERE = 1, V4_CLOCK_LOST = 2, V4_CLOCK_SHIFT = 16 };                           /* V4_CL_CLOCK; tenths of MHz */
enum { V4_X_REREADS = 22 };     /* registers of the exchange that fnxs_host.h does not name */
#define V4_DMA_BYTES 8u         /* DMA address of a word: 8 * address */
#define V4_DMA_MOST 8192u       /* most bytes in one call */
#endif
