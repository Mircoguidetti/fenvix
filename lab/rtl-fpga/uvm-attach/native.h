// What the files written by native_gen.cpp include. Every value is 0 to 65535 in a uint32_t; a sum keeps its carry in bit 16.
#pragma once
#include <cstddef>
#include <cstdint>
extern "C" void native_stop(size_t instruction, uint32_t address);      // never returns: the program broke a rule of the ISA
template <unsigned T> static inline __attribute__((always_inline)) uint32_t lut(uint32_t a, uint32_t b, uint32_t c, uint32_t d) {   // bit i of T: value when (d,c,b,a) = i
    auto p = [&](int i) -> uint32_t { switch (T >> (2 * i) & 3) { case 0: return 0u; case 1: return ~a; case 2: return a; default: return ~0u; } };
    auto q = [&](int i) -> uint32_t { return (T >> (4 * i) & 3) == (T >> (4 * i + 2) & 3) ? p(2 * i) : (p(2 * i) & ~b) | (p(2 * i + 1) & b); };
    auto r = [&](int i) -> uint32_t { return (T >> (8 * i) & 15) == (T >> (8 * i + 4) & 15) ? q(2 * i) : (q(2 * i) & ~c) | (q(2 * i + 1) & c); };
    return ((T & 255) == (T >> 8) ? r(0) : (r(0) & ~d) | (r(1) & d)) & 0xffff;
}
