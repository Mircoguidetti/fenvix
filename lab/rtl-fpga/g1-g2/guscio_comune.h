// G1: parte C++ comune del guscio generato (vedi guscio_comune.cpp). La parte propria di ogni chip la scrive genera.py.
#pragma once
#include "svdpi.h"
#include <stdint.h>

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

// U3, the registers and memories that a bench reaches by name (uvm_hdl_*, uvm_hdl_fnx.cpp). The table comes from genera.py
// --backdoor; without it every access stops with a message.
struct FnxgName {
    const char *path;                   // as the bench writes it, after the path of the chip's instance
    const char *engine;                 // name in the .fnxm file
    int memory, width, left, right;     // left, right: the packed range, for bits and slices (-1, -1: none allowed)
    int first, last, reversed;          // memories: the declared range; reversed: word `last` is entry 0 of the engine
    int blocking;                       // the chip writes it with `=` at the edge: right after it the new value is read
    const char *no_write;               // why a write must stop, nullptr if it may be done
    const char *note;                   // warnings, one on each line, each said once for each chip when a register with it is
                                        // written; nullptr if none
};
// moment(): 0 between two edges, 1 an edge of the clock that the wrapper has not seen yet, 2 after it and before the `<=`;
// refresh(): the outputs and the copies of registers from the engine again; stop(text): $fatal. They are functions that the
// wrapper module exports, called in the scope of its instance; refresh returns 0 if done.
int fnxg_names(void *g, const char *path, const struct FnxgName *names, int n, int (*moment)(), int (*refresh)(),
               void (*stop)(const char *));                                              // 0 = done
// a chip with asynchronous resets (multi_clock.py): the registers of each reset with the value it gives (16-bit words), the last one
// has k = -1. covered(k): 1 if the next step of the engine would put that value over what a bench writes
struct FnxgReset { int k; const char *engine; int width; const uint16_t *value; };
int fnxg_resets(void *g, const struct FnxgReset *resets, int (*covered)(int));           // 0 = done, before fnxg_names
// how a bench writes one word of a memory: early: early_reads.py, "" if the program has no early read; copied: the memories (names in the .fnxm file, the last one
// nullptr) that the logic in the wrapper reads from a copy of its own; copy(k, entry, part, value): 32 bits of one word of copy k, part 0 last: then the word is written
int fnxg_memories(void *g, const char *early, const char *const *copied, int (*copy)(int, int, int, int));      // 0 = done
int fnxg_reset(void *g, int k);                                                          // the registers of reset k take it
// a chip with asynchronous resets or more clocks: what the changes of the inputs and the edges of the clocks say to each other, see Moves
// in guscio_comune.cpp and body() in multi_clock.py. A result < 0 (open, gone and missing: not 0) is a stop, and fnxg_moves_why says it
void *fnxg_moves(const char *inputs, const char *clocks);
const char *fnxg_moves_why(void *m);
int fnxg_moves_change(void *m, int k, int same, int ticks);
int fnxg_moves_open(void *m, int k, int changes, int later);
int fnxg_moves_reads(void *m, int k);
int fnxg_moves_reset(void *m, int k, int i, int sampled, int ticks);
int fnxg_moves_gone(void *m, int k, int i, int active, int number);
int fnxg_moves_tick(void *m);
int fnxg_moves_edge(void *m, int k, int v, int steps);
int fnxg_moves_missing(void *m, int steps);
enum { FNXG_CHECK, FNXG_READ, FNXG_DEPOSIT, FNXG_FORCE, FNXG_RELEASE };
// 1 = done, and *why has a warning or ""; 0 = not done, and *why has the reason. limit: the bits of the bench's buffer
int fnxg_hdl(int what, const char *path, svLogicVecVal *value, int limit, const char **why);
void fnxg_hdl_linked();                 // called once by uvm_hdl_fnx.cpp: from then on the state before each edge is kept
}
