// G1: parte C++ comune del guscio generato (vedi guscio_comune.cpp). La parte propria di ogni chip la scrive genera.py.
#pragma once
#include "svdpi.h"

extern "C" {
// apre un guscio (un'istanza del chip): file .fnxm, nome del chip, sha256 atteso del file, porte di ingresso (nome e
// larghezza) e uscite (nome del registro nel file .fnxm, larghezza, tipo FNXN_REG); nullptr = errore (fnxg_errore(0))
void *fnxg_apri(const char *file, const char *chip, const char *sha_atteso, int n_in, const char *const *nomi_in,
                const int *w_in, int n_out, const char *const *nomi_out, const int *w_out, const int *tipo_out);
const char *fnxg_errore(void *g);
void fnxg_x_ferma(void *g, int si);
int fnxg_iniziali(void *g, svBitVecVal **uscite);                                        // 0 = fatto
int fnxg_ciclo(void *g, const svLogicVecVal *const *ingressi, svBitVecVal **uscite);    // 0 = fatto
void fnxg_chiudi(void *g);
}
