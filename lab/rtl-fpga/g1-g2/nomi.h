// G2: ricerca per nome in C++ sopra il modello del motore (vedi nomi.cpp).
#pragma once
#include <cstdint>

enum { FNXN_IN = 1, FNXN_REG = 2, FNXN_OUT = 3, FNXN_MEM = 4 };

extern "C" {
void *fnxn_carica(const char *testo_fnxm);
const char *fnxn_errore_caricamento();
void fnxn_libera(void *n);
const char *fnxn_errore(void *n);
int fnxn_quanti(void *n);
int fnxn_trova(void *n, const char *nome);          // indice della voce, -1 (testo in fnxn_errore); ingressi "in:NOME", uscite "out:NOME"
int fnxn_descrivi(void *n, int i, int *tipo, int *w, int *np, int *prof, const char **nome);
int fnxn_da_foto(void *n, int i);
int fnxn_leggi(void *n, void *m, int i, long voce, uint16_t *parole);
int fnxn_scrivi(void *n, void *m, int i, const uint16_t *parole);
}
