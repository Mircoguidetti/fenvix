/* Mappa della CL della fase 3 (P9): registri OCL e finestra PCIS. Stessi valori dei localparam di
 * lab/rtl-fpga/fase3/rtl/fnx_cl.sv e della tabella di docs/rtl-fpga/contratti/CL.md (test_cl.py li confronta). */
#ifndef FNX_CL_MAPPA_H
#define FNX_CL_MAPPA_H

/* registri OCL (BAR0), offset in byte, 32 bit */
#define OCL_ID        0x00u   /* identità, solo lettura */
#define OCL_VERSIONE  0x04u   /* versione della CL, solo lettura */
#define OCL_ERRORI    0x08u   /* errori della CL: scrivendo 1 un bit si spegne */
#define OCL_PAROLE    0x0Cu   /* parole scritte dal PCIS, solo lettura */
#define OCL_IND_ADDR  0x10u   /* accesso indiretto alla porta: indirizzo (h_addr) */
#define OCL_IND_WLO   0x14u   /* dato da scrivere, bit 31-0 */
#define OCL_IND_WHI   0x18u   /* dato da scrivere, bit 63-32 */
#define OCL_IND_CMD   0x1Cu   /* 1: scrive il dato all'indirizzo; 0: legge */
#define OCL_IND_RLO   0x20u   /* dato letto, bit 31-0 */
#define OCL_IND_RHI   0x24u   /* dato letto, bit 63-32 */
#define OCL_MACCH     0x40u   /* + 4k: registro k della macchina (h_addr 0x8000_0000 + k), bit 31-0 */

#define CL_ID         0x464E5833u   /* "FNX3" */
#define CL_VERSIONE   1u

/* bit degli errori della CL */
#define CLE_PARZIALE  0x1u   /* corsia PCIS con byte enable parziale: parola scartata */
#define CLE_FUORI     0x2u   /* indirizzo PCIS sopra i 32 GiB della finestra */
#define CLE_AVVIO     0x4u   /* avvio dall'OCL con una scrittura PCIS non finita: rifiutato */
#define CLE_BURST     0x8u   /* burst non INCR o AxSIZE diverso da 6 */

/* registri della macchina (k) e porta dell'host (fnx_macchina.sv) */
#define M_VCPL   0
#define M_AVVIO  1
#define M_STATO  2
#define M_ERR    3
#define M_CICLO  4
#define M_NVC    5
#define A_MACCH(k)        (0x80000000u | (unsigned)(k))
#define A_CORE(c, sp, o)  (((unsigned)(c) << 20) | ((unsigned)(sp) << 18) | (unsigned)(o))
#define SP_REG   0
#define SP_MEM   1
#define SP_PROG  2
#define SP_TAB   3
#define TAB_LUNGHEZZA  32
#define TAB_NXSEND     33
#define TAB_XSEND      4096

/* finestra PCIS: la parola h_addr sta al byte h_addr * 8 */
#define PCIS_BYTE(a)  ((uint64_t)(a) << 3)

/* tempo massimo di una transazione della shell (caso peggiore, P9 §2) e chiamata XDMA più grande */
#define XDMA_MAX_BYTE 8192u

#endif
