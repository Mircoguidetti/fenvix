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
int fnxn_trova(void *n, const char *nome);          // registro o memoria (anche con `.` al posto di `/`); -1 = errore
int fnxn_trova_esatto(void *n, const char *nome);   // registro o memoria, nome esatto
int fnxn_trova_in(void *n, const char *nome);       // ingresso
int fnxn_trova_out(void *n, const char *nome);      // uscita
int fnxn_descrivi(void *n, int i, int *tipo, int *w, int *np, int *prof, const char **nome);
int fnxn_da_foto(void *n, int i);
long fnxn_offset(void *n, int i);                    // place in the picture of the state (fnxm_stato)
int fnxn_leggi(void *n, void *m, int i, long voce, uint16_t *parole);
int fnxn_scrivi(void *n, void *m, int i, const uint16_t *parole);
// one word of a memory (entry `voce`), with the early reads done again; 0 = done. fnxn_early gives first how their addresses are made
// (early_reads.py), and must be called if the program has any. fnxn_no_word: why the memory i cannot be written, or nullptr
int fnxn_early(void *n, const char *text);
const char *fnxn_no_word(void *n, int i);
int fnxn_scrivi_parola(void *n, void *m, int i, long voce, const uint16_t *parole);
}
