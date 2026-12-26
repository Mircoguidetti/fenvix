// The sum of a ring, as the host makes it again: the same as rtl/pk_ring_sum.sv. h, w: words of 32 bits, lowest first, as they come from the link.
#pragma once
#include <cstdint>
namespace ring_sum {
constexpr uint64_t NAME = 0x666e7872696eull;                    // the sum of ring r of agent a starts from {NAME, a, r}; buses have one ring, 0
inline uint64_t start(int agent, int ring) { return NAME << 16 | (uint64_t)(agent & 255) << 8 | (uint64_t)ring; }
inline uint64_t fold(uint64_t h) { return h ^ h << 1 ^ h << 3 ^ h << 4; }     // h below 2^60, times x^64
inline uint64_t after8(uint64_t s) { return s << 8 ^ fold(s >> 56); }
inline uint64_t after32(uint64_t s) { return s << 32 ^ fold(s >> 32); }
inline uint64_t add64(uint64_t s, uint64_t x) { return after32(after32(s)) ^ x; }
inline uint64_t add32(uint64_t s, uint32_t x) { return after32(s) ^ x; }
inline uint64_t add8(uint64_t s, uint32_t x) { return after8(s) ^ x; }
inline uint64_t after1024(uint64_t s) {                                         // x^1024 = x^48 + x^16 + x^4 + x^3 + x
    const unsigned __int128 w = s, r = w << 48 ^ w << 16 ^ w << 4 ^ w << 3 ^ w << 1;
    return (uint64_t)r ^ fold((uint64_t)(r >> 64));                             // the high part is below 2^48
}
inline uint64_t two(const uint32_t *w) { return w[0] | (uint64_t)w[1] << 32; }

// Record of a core: head of 83 bits, 8 words of 64 (only the ones in the mask of the head were written by this message).
inline uint64_t tile_record(uint64_t s, const uint32_t *h, const uint32_t *data) {
    const uint32_t mask = h[1] >> 9 & 255;
    if (!(h[2] >> 18 & 1)) for (int j = 0; j < 8; j++) if (mask >> j & 1) s = add64(s, two(data + 2 * j));      // bit 82: longer than 8 beats, words not summed
    return add64(add32(s, h[2]), two(h));
}
// Request of a bus: head of 88 bits, 8 banks of 72 bits {mask, data}. The words went by from the bank of the address on.
inline uint64_t request(const uint32_t *h, const uint32_t *banks) {
    uint64_t s = 0;
    const uint32_t size = h[1] >> 4 & 7, op = h[1] >> 10 & 7, have = h[1] >> 13 & 255, first = h[0] >> 3 & 7;
    if (!(op < 2 && size == 7)) for (uint32_t i = 0; i < 8; i++) {
        const uint32_t b = (first + i) & 7;
        if (have >> b & 1) s = add64(add8(s, banks[3 * b + 2]), two(banks + 3 * b));
    }
    return add64(add32(s, h[2]), two(h));
}
inline uint64_t bus_record(uint64_t s, const uint32_t *event, const uint32_t *h, const uint32_t *banks) { return add64(add64(after1024(s), request(h, banks)), two(event)); }
}  // namespace ring_sum
