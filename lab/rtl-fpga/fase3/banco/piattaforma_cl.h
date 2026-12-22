// Shell finta della fase 3 (P9): collegamento con il banco (piattaforma_cl.cpp).
#ifndef PIATTAFORMA_CL_H
#define PIATTAFORMA_CL_H
#include <cstdint>

class Vfnx_cl;

struct finta_stat {
    long transazioni;        // transazioni OCL e PCIS finite
    long max_cicli;          // tempo più lungo di una transazione dal suo invio
    long oltre_8us;          // transazioni sopra i 2.000 cicli
    long errori_protocollo;  // errori di protocollo visti dal maestro
};

// n CL già costruite; tick(ctx, f) fa un ciclo di clock della FPGA f (e il banco ci legge la traccia)
void finta_collega(int n, Vfnx_cl **m, void (*tick)(void *, int), void *ctx);
void finta_opzioni(uint64_t seme, int bar4_spezza);
finta_stat finta_statistiche();
const char *finta_errore();
void finta_azzera_errore();
long finta_cicli(int f);
// prove dirette: AxSIZE/AxBURST della prossima chiamata PCIS; n operazioni OCL (terne tipo, offset, valore; tipo 0
// scrittura, 1 lettura, 2 reset della CL) fatte una dopo ogni battuta presa della prossima chiamata PCIS
void finta_forza(int size, int burst);
// prove: dopo altri n cicli della FPGA scelta ogni accesso OCL fallisce (0: nessun limite)
void finta_limite(long cicli_in_piu);
void finta_durante(const uint32_t *op, int n);
int finta_durante_ris(uint32_t *out, int max);
#endif
