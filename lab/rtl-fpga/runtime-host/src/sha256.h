/* SHA-256 (FIPS 180-4) */
#ifndef FNX_SHA256_H
#define FNX_SHA256_H
#include <stddef.h>
#include <stdint.h>
struct sha256 { uint32_t h[8]; uint64_t n; uint8_t b[64]; };
void fnx_sha256_inizia(struct sha256 *s);
void fnx_sha256_aggiungi(struct sha256 *s, const void *d, size_t n);
void fnx_sha256_finisci(struct sha256 *s, uint8_t out[32]);
#endif
