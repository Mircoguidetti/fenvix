// What enters FnxTop, the same for run_model.cpp and run_verilator.cpp: the non-zero words of the program go in through the load
// port, one per cycle, with the reset high; then the reset falls and nothing enters any more.
// Parendi's Main.sv keeps the reset high for 5 cycles: here for as long as the load lasts, and never less than 5.
#pragma once
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <string>
#include <utility>
#include <vector>

struct Stimulus {
    std::vector<std::pair<uint32_t, uint64_t>> words;
    long reset_cycles = 5;

    explicit Stimulus(const std::string &hex_file) {
        std::ifstream f(hex_file);
        std::string word;
        uint32_t address = 0;
        while (f >> word) {
            if (word.size() != 16 || word.find_first_not_of("0123456789abcdefABCDEF") != std::string::npos) {
                fprintf(stderr, "%s: unexpected text %s\n", hex_file.c_str(), word.c_str());
                exit(2);
            }
            uint64_t v = strtoull(word.c_str(), nullptr, 16);
            if (v) words.push_back({address, v});
            address++;
        }
        if (address != 8192 || words.empty()) {
            fprintf(stderr, "%s: %u words, expected 8192 and not all zero\n", hex_file.c_str(), address);
            exit(2);
        }
        reset_cycles = std::max<long>(5, (long)words.size());
    }
    bool reset(long cycle) const { return cycle < reset_cycles; }
    bool load(long cycle) const { return cycle < (long)words.size(); }
    uint32_t address(long cycle) const { return load(cycle) ? words[cycle].first : 0; }
    uint64_t data(long cycle) const { return load(cycle) ? words[cycle].second : 0; }
};
