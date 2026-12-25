/* The register map of the v4 machine (core-v4/rtl/fnx4_macchina.sv, fnx4_core.sv) and of its CL (cl-v4-exchange/rtl): the only place of
 * the host program with these numbers. tests/map.py tries every one of them on the simulated circuit. Phase 3 has a map of its own,
 * fnx_cl_mappa.h, which is another machine: neither includes the other. */
#ifndef FNX_V4_MAP_H
#define FNX_V4_MAP_H

/* ---- host port of an FPGA: a 32-bit address, 64-bit words ---- */
/* a core: core << 20 | space << 18 | place */
enum { V4_SP_REG = 0, V4_SP_MEM = 1, V4_SP_PROG = 2, V4_SP_CTL = 3 };
/* the control space of a core: the table of LUT at 0-31, then */
enum { V4_CTL_LENGTH = 32, V4_CTL_RD = 33, V4_CTL_MEMORY = 34, V4_CTL_MAILBOX = 8192 };       /* mailbox: + 2 * place + copy */
/* the machine: 1 << 31 | zone << 28 | place */
enum { V4_Z_REG = 0, V4_Z_AGENDA = 1, V4_Z_COLLECT = 2, V4_Z_DELIVER = 3, V4_Z_ARRIVALS = 4, V4_Z_DEPARTURES = 5 };
/* collect and deliver: 4 words for each step; arrivals and departures: 2 for each batch, and 2 * batch of the departures reads the
 * copies on their way */
enum {
  V4_R_VCPL = 0, V4_R_START = 1, V4_R_STATE = 2, V4_R_ERRORS = 3, V4_R_CYCLE = 4, V4_R_DONE = 5, V4_R_J = 6, V4_R_N = 7, V4_R_MASK = 8,
  V4_R_RUN = 9, V4_R_HELD = 10, V4_R_WORD = 11, V4_R_HAS_STOP = 12, V4_R_NAGENDA = 13, V4_R_NCOLLECT = 14, V4_R_NSTATE = 15, V4_R_RND = 16,
  V4_R_Q = 17, V4_R_SIZES = 18, V4_R_SIZES2 = 19, V4_R_SIZES3 = 20
};
enum { V4_STOPPED = 0, V4_PREPARING = 1, V4_RUNNING = 2, V4_DRAINING = 3 };                    /* V4_R_STATE */
/* the bits of V4_R_ERRORS, written at 1 to clear them */
enum { V4_E_COMMAND = 1, V4_E_LINK_X = 2, V4_E_LINK_Y = 4, V4_E_ARRIVAL = 8, V4_E_EMPTY = 16, V4_E_FULL = 32, V4_E_MISSING = 64, V4_E_OVER_Q = 128 };

/* ---- what no register tells ---- */
#define V4_REGISTERS 2048u      /* registers of a core, */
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
  V4_CL_ADDRESS = 0x10, V4_CL_WRITE_LOW = 0x14, V4_CL_WRITE_HIGH = 0x18, V4_CL_COMMAND = 0x1C, V4_CL_READ_LOW = 0x20, V4_CL_READ_HIGH = 0x24,
  V4_CL_RESET = 0x30, V4_CL_DIRECT = 0x40, V4_CL_EXCHANGE = 0x200            /* direct: + 4 * register of the machine, 0-15 */
};
#define V4_CL_IDENTITY 0x464E5833u
#define V4_CL_VERSION_1 1u
#define V4_CL_ALL_ERRORS 0x1Fu
enum { V4_CL_READ = 0, V4_CL_WRITE = 1 };                                                      /* V4_CL_COMMAND */
enum { V4_X_REREADS = 22 };     /* registers of the exchange that fnxs_host.h does not name */
#define V4_DMA_BYTES 8u         /* DMA address of a word: 8 * address */
#define V4_DMA_MOST 8192u       /* most bytes in one call */
#endif
