/* The words that the cores of one FPGA load before a recorded run, and what they must hold after it: written by tests/record.py from the loader of the
 * core (core-v4/modello/carica4.py), read by board.c, which decides nothing about them. One file for each FPGA that can be the real one.
 *
 * FNXW, little endian: header, `loads` pieces, `states` pieces, SHA-256 of all that is before it. A piece: address and count (bit 31: these words read back what
 * was written, bit 30: they are all 0 and are not in the file), then the words of 64 bits. A piece never crosses a space of the host port (1 << 18 words). */
#ifndef SMALL_CL_WORDS_H
#define SMALL_CL_WORDS_H
#include <stddef.h>
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif

enum { WORDS_MAGIC = 0x57584E46, WORDS_VERSION = 1, SPACE_WORDS = 1 << 18, MOST_WORDS = 1 << 26 };
struct shape { uint32_t nx, ny, l, dt, cn, w, cp, nlot, nag, xf, nrighe, nrac, ncon, p; };       /* the first five must be the same in the circuit, the others at least so */
/* the first size that is not good for what needs `need`, or NULL; exact: every size must be the same */
const char *shape_misfit(const struct shape *circuit, const struct shape *need, int exact, uint32_t *is, uint32_t *wants);
struct words_header {
  uint32_t magic, version;
  struct shape shape;
  uint32_t fpgas, real, vcycles, mask, until, run_address, departures, loads, states;       /* vcycles: asked for; until: where the run ends */
  uint8_t recording[32];                               /* SHA-256 of the recording that goes with it */
};
struct piece { uint32_t address, count; int reads_back; const uint64_t *d; };
struct words { struct words_header h; struct piece *load, *state; uint64_t *memory; size_t loaded; };       /* loaded: words of the load, zeros included */

/* 0, or -1 and `error`: the file is whole, its digest is right, and it goes with that recording */
int words_load(struct words *w, const char *path, const char *recording, char *error, size_t size);
void words_free(struct words *w);

void sha256(const void *data, size_t n, uint8_t out[32]);
#ifdef __cplusplus
}
#endif
#endif
