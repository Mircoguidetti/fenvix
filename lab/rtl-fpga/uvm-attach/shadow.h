// The same chip in Verilator, seen by name (shadow.cpp). Used by attach_engine.cpp for the comparison at every cycle and by taps_test.cpp.
#pragma once
#include <cstdint>
#include <string>
#include <vector>
struct Seen {                               // one register, or one memory of the Verilog
    uint8_t *data = nullptr;
    int bits = 0, bytes = 0, depth = 0;     // bytes of one element; depth 0: a register
    bool rising = false;                    // declared [0:N-1]: element i of the converter is word N-1-i
    uint32_t word(int element, int k) const {       // 32-bit word k of an element, in the order of the converter
        const uint8_t *p = data + (size_t)(depth ? (rising ? depth - 1 - element : element) : 0) * bytes;
        if (bytes == 1) return k ? 0 : *p;
        if (bytes == 2) return k ? 0 : *(const uint16_t *)p;
        return 4 * k < bytes ? ((const uint32_t *)p)[k] : 0;
    }
    void put(int element, int k, uint32_t x) const {
        uint8_t *p = data + (size_t)(depth ? (rising ? depth - 1 - element : element) : 0) * bytes;
        if (bytes == 1) { if (!k) *p = (uint8_t)x; }
        else if (bytes == 2) { if (!k) *(uint16_t *)p = (uint16_t)x; }
        else if (4 * k < bytes) ((uint32_t *)p)[k] = x;
    }
};
struct Shadow {
    virtual ~Shadow() {}
    virtual Seen find(const std::string &name) = 0;             // name of the converter: a/b/r or a/b/g_x_3.r
    virtual bool set(const std::string &port, uint64_t value) = 0;
    virtual std::vector<uint32_t> get(const std::string &port) = 0;     // empty: no such port
    virtual void settle() = 0;                                  // before the edge
    virtual void edge() = 0;                                    // after it: registers and outputs are the new ones
};
extern "C" Shadow *shadow_new();
