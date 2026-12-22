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
// prove: i prossimi n pezzi scritti con pf_bar4_scrivi si perdono nella shell (la CL non li vede: l'host deve uscire
// per tempo massimo)
void finta_perdi_bar4(int n);
// prove dei canali AXI (una battuta per transazione; righe da 64 byte): 1 dato d cicli prima dell'indirizzo; 2 AW e AR
// insieme sulla stessa riga; 3 due scritture con bready basso d cicli; 4 due letture con rready basso d cicli;
// 5 `avvio` dall'OCL (0x44) al ciclo 0 e una scrittura con AW al ciclo d; 6 scrittura con AW al ciclo 0 e `bready`
// basso fino al ciclo 100, `avvio` dall'OCL (0x44) al ciclo d; 7 e 8 come 5 e 6 con l'`avvio` indiretto (0x1C = 1,
// IND_ADDR già scritto con 0x8000_0001). dati: 16 parole (righe a e b), letti: 16 parole;
// info[0] ciclo dell'AW (o AR) preso della prima transazione, info[1] ciclo in cui l'OCL ha preso indirizzo e dato
int finta_canali(int caso, long d, uint64_t riga_a, uint64_t riga_b, const uint64_t *dati, uint64_t *letti, long *info);
int finta_durante_ris(uint32_t *out, int max);
#endif
