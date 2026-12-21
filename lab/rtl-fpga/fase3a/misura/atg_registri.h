/* Registri del generatore PCIM di AWS (cl_tst.sv, aws/aws-fpga ramo f2, commit c0671419), offset dalla sua base OCL.
 * Fonte: commenti di cl_tst.sv r. 162-257 e sequenza di verif/tests/cl_dram_hbm_dma_utils.svh r. 206-300.
 * Base: 0x0000 in cl_dram_hbm_dma (agfi-09d63a981b83fa3ea), 0x1100 in cl_sde (agfi-0925b211f5a81b071). */
#ifndef ATG_REGISTRI_H
#define ATG_REGISTRI_H

#define ATG_MODO        0x000  /* bit 3 confronto, 4 sync, 5 giri contati, 6 indirizzo dei giri, 13:8 e 21:16 spostamento */
#define ATG_VIA         0x008  /* bit 0 scritture, bit 1 letture; in lettura: bit 0/1 in corso, bit 2 risposte attese */
#define ATG_AZZERA      0x00c  /* bit 1: azzera il contatore dei posti di lettura (r. 432, 935) */
#define ATG_NUM_ISTR    0x010  /* 15:0 ultimo indice delle scritture, 31:16 delle letture (conta da 0) */
#define ATG_IN_VOLO     0x014  /* letture in volo meno 1 (r. 306, 397); partenza 31 */
#define ATG_W_INDICE    0x01c
#define ATG_W_IND_BASSO 0x020
#define ATG_W_IND_ALTO  0x024
#define ATG_W_DATO      0x028
#define ATG_W_META      0x02c  /* 7:0 beat meno 1; scrivere qui scrive l'istruzione e fa salire l'indice */
#define ATG_ACCESO      0x030  /* scritto a 1 come la sequenza AWS (utils r. 242); per PCIM non collegato (cl_pcim_mstr.sv r. 47) */
#define ATG_R_INDICE    0x03c
#define ATG_R_IND_BASSO 0x040
#define ATG_R_IND_ALTO  0x044
#define ATG_R_DATO      0x048
#define ATG_R_META      0x04c
#define ATG_W_CONTE     0x080  /* conferme di scrittura (bresp) dal "via" (r. 668-671), 64 bit */
#define ATG_R_CONTE     0x088  /* letture mandate dal "via", 64 bit */
#define ATG_W_GIRI      0x090
#define ATG_R_GIRI      0x098
#define ATG_R_RISPOSTE  0x0a0
#define ATG_ERRORE      0x0b0  /* bit 0 errore di confronto; scrivere 1 lo cancella */
#define ATG_W_GIRI_CFG  0x0c0  /* giri di scrittura (con il bit 5 di ATG_MODO), 64 bit */
#define ATG_R_GIRI_CFG  0x0c8
#define ATG_BRESP_ERR   0x0d0
#define ATG_RRESP_ERR   0x0d8
#define ATG_W_TEMPO     0x0f0  /* cicli con la macchina di scrittura occupata, 64 bit */
#define ATG_R_TEMPO     0x0f8  /* cicli dal "via" all'ultima risposta di lettura, 64 bit */

#define ATG_MODO_CONFRONTO (1u << 3)
#define ATG_MODO_SYNC      (1u << 4)
#define ATG_MODO_GIRI      (1u << 5)
#define ATG_MODO_IND_GIRI  (1u << 6)
#define ATG_MODO_ID_SALE   ((1u << 24) | (1u << 26))  /* come la sequenza AWS (utils r. 309-310) */

#define CICLO_NS 4.0   /* clk_main_a0 a 250 MHz (specifica della shell) */

#endif
