/* See words.h. */
#include "words.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ------------------------------------------------------------------ SHA-256 (FIPS 180-4) */
static const uint32_t K[64] = {
  0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
  0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da, 0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
  0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
  0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2};
static uint32_t turn(uint32_t x, int n) { return x >> n | x << (32 - n); }
static void block(uint32_t s[8], const uint8_t *p) {
  uint32_t w[64], v[8];
  for (int i = 0; i < 16; i++) w[i] = (uint32_t)p[4 * i] << 24 | (uint32_t)p[4 * i + 1] << 16 | (uint32_t)p[4 * i + 2] << 8 | p[4 * i + 3];
  for (int i = 16; i < 64; i++)
    w[i] = w[i - 16] + (turn(w[i - 15], 7) ^ turn(w[i - 15], 18) ^ w[i - 15] >> 3) + w[i - 7] + (turn(w[i - 2], 17) ^ turn(w[i - 2], 19) ^ w[i - 2] >> 10);
  memcpy(v, s, sizeof v);
  for (int i = 0; i < 64; i++) {
    uint32_t a = v[7] + (turn(v[4], 6) ^ turn(v[4], 11) ^ turn(v[4], 25)) + ((v[4] & v[5]) ^ (~v[4] & v[6])) + K[i] + w[i];
    uint32_t b = (turn(v[0], 2) ^ turn(v[0], 13) ^ turn(v[0], 22)) + ((v[0] & v[1]) ^ (v[0] & v[2]) ^ (v[1] & v[2]));
    memmove(v + 1, v, 7 * sizeof *v);
    v[4] += a;
    v[0] = a + b;
  }
  for (int i = 0; i < 8; i++) s[i] += v[i];
}
void sha256(const void *data, size_t n, uint8_t out[32]) {
  uint32_t s[8] = {0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19};
  const uint8_t *p = data;
  uint8_t last[128] = {0};
  const uint64_t bits = (uint64_t)n * 8;
  size_t rest = n % 64, tail = rest < 56 ? 64 : 128;
  for (size_t i = 0; i + 64 <= n; i += 64) block(s, p + i);
  if (rest) memcpy(last, p + n - rest, rest);
  last[rest] = 0x80;
  for (int i = 0; i < 8; i++) last[tail - 1 - (size_t)i] = (uint8_t)(bits >> 8 * i);
  for (size_t i = 0; i < tail; i += 64) block(s, last + i);
  for (int i = 0; i < 32; i++) out[i] = (uint8_t)(s[i / 4] >> (24 - 8 * (i % 4)));
}

/* ------------------------------------------------------------------ the shape */
const char *shape_misfit(const struct shape *c, const struct shape *n, int exact, uint32_t *is, uint32_t *wants) {
  const struct { const char *name; uint32_t is, wants; int same; } z[] = {
    {"NX", c->nx, n->nx, 1}, {"NY", c->ny, n->ny, 1}, {"L", c->l, n->l, 1}, {"DT", c->dt, n->dt, 1}, {"CN", c->cn, n->cn, 1}, {"W", c->w, n->w, 0}, {"CP", c->cp, n->cp, 0}, {"NLOT", c->nlot, n->nlot, 0},
    {"NAG", c->nag, n->nag, 0}, {"XF", c->xf, n->xf, 0}, {"NRIGHE", c->nrighe, n->nrighe, 0}, {"NRAC", c->nrac, n->nrac, 0}, {"NCON", c->ncon, n->ncon, 0}, {"P", c->p, n->p, 0}};
  for (size_t i = 0; i < sizeof z / sizeof *z; i++)
    if (exact || z[i].same ? z[i].is != z[i].wants : z[i].is < z[i].wants) { *is = z[i].is; *wants = z[i].wants; return z[i].name; }
  return NULL;
}

/* ------------------------------------------------------------------ the file */
static uint8_t *whole(const char *path, size_t *n) {
  FILE *f = fopen(path, "rb");
  uint8_t *d = NULL;
  long size;
  if (!f) return NULL;
  if (fseek(f, 0, SEEK_END) == 0 && (size = ftell(f)) > 0 && fseek(f, 0, SEEK_SET) == 0 && (d = malloc((size_t)size)) && fread(d, 1, (size_t)size, f) != (size_t)size) {
    free(d);
    d = NULL;
  }
  if (d) *n = (size_t)size;
  fclose(f);
  return d;
}

struct reader { const uint8_t *p, *end; };
static int take(struct reader *r, void *to, size_t n) {
  if ((size_t)(r->end - r->p) < n) return -1;
  memcpy(to, r->p, n);
  r->p += n;
  return 0;
}
/* the pieces of a list. First time (memory NULL) only their sizes: the words that they need are added to `total` */
static int pieces(struct reader *r, struct piece *q, uint32_t n, uint64_t *memory, size_t *total) {
  for (uint32_t i = 0; i < n; i++) {
    uint32_t x[2];
    if (take(r, x, sizeof x)) return -1;
    const uint32_t count = x[1] & 0x3FFFFFFFu;
    const int zeros = x[1] >> 30 & 1;
    if (!count || count > SPACE_WORDS || x[0] / SPACE_WORDS != (x[0] + (count - 1)) / SPACE_WORDS || *total + count > MOST_WORDS) return -1;
    if (!zeros && (size_t)(r->end - r->p) < 8 * (size_t)count) return -1;
    if (memory) {
      if (zeros) memset(memory + *total, 0, 8 * (size_t)count);
      else memcpy(memory + *total, r->p, 8 * (size_t)count);
      q[i] = (struct piece){x[0], count, (int)(x[1] >> 31), memory + *total};
    }
    if (!zeros) r->p += 8 * (size_t)count;
    *total += count;
  }
  return 0;
}

int words_load(struct words *w, const char *path, const char *recording, char *error, size_t size) {
  size_t n = 0, m = 0, total = 0, loads = 0;
  uint8_t digest[32], *d = whole(path, &n), *r = whole(recording, &m);
  const char *why = NULL;
  memset(w, 0, sizeof *w);
  if (!d || !r) why = d ? "cannot read its recording" : "cannot be read";
  else if (n < sizeof w->h + 32) why = "is not a whole file of words";
  else {
    struct reader x = {d, d + n - 32};
    sha256(d, n - 32, digest);
    (void)take(&x, &w->h, sizeof w->h);
    if (w->h.magic != WORDS_MAGIC || w->h.version != WORDS_VERSION) why = "is not a file of words of this version";
    else if (memcmp(digest, d + n - 32, 32) != 0) why = "has been changed: its digest is wrong";
    else {
      sha256(r, m, digest);
      if (memcmp(digest, w->h.recording, 32) != 0) why = "goes with another recording";
    }
    if (!why && (w->h.fpgas < 2 || w->h.fpgas > 8 || w->h.real >= w->h.fpgas || w->h.departures > 64 || w->h.loads > MOST_WORDS || w->h.states > MOST_WORDS)) why = "has an impossible header";
    if (!why) {
      const struct reader start = x;
      if (pieces(&x, NULL, w->h.loads, NULL, &total) || (loads = total, pieces(&x, NULL, w->h.states, NULL, &total)) || x.p != x.end) why = "has an impossible piece";
      else {
        w->load = calloc(w->h.loads + 1u, sizeof *w->load);
        w->state = calloc(w->h.states + 1u, sizeof *w->state);
        w->memory = malloc(8 * (total + 1));
        if (!w->load || !w->state || !w->memory) why = "does not fit in memory";
        else {
          x = start;
          total = 0;
          (void)pieces(&x, w->load, w->h.loads, w->memory, &total);
          (void)pieces(&x, w->state, w->h.states, w->memory, &total);
          w->loaded = loads;
        }
      }
    }
  }
  free(d);
  free(r);
  if (!why) return 0;
  snprintf(error, size, "%s %s", path, why);
  words_free(w);
  return -1;
}
void words_free(struct words *w) {
  free(w->load);
  free(w->state);
  free(w->memory);
  w->load = w->state = NULL;
  w->memory = NULL;
}
