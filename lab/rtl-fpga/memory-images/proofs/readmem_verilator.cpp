// The reader of $readmem files of Verilator 5.054 itself (VL_READMEM_N of verilated.cpp), on a list of cases.
// Each line of the list: FILE hex BITS DEPTH LSB START END(18446744073709551615 = none) FILL. For each case one line: "ok W WORDS..." or
// "stop W", where W is 1 if it said that the file is short. Words in hexadecimal, FILL (0 or 1) is what every bit is before.
#include "verilated.h"
#include <cstdio>
#include <cstring>
#include <fstream>
#include <iostream>
#include <string>
#include <sys/wait.h>
#include <unistd.h>
#include <vector>

template <typename T> static void small(bool hex, int bits, uint64_t depth, int lsb, const std::string& f, uint64_t s, uint64_t e, int fill) {
    std::vector<T> m(depth, fill ? static_cast<T>(~0ULL >> (64 - bits)) : 0);
    VL_READMEM_N(hex, bits, depth, lsb, f, m.data(), s, e);
    for (T x : m) std::printf(" %llx", static_cast<unsigned long long>(x));
}

int main() {
    std::string f;
    uint64_t depth, s, e;
    int hex, bits, lsb, fill;
    while (std::cin >> f >> hex >> bits >> depth >> lsb >> s >> e >> fill) {
        int out[2], err[2];
        if (pipe(out) || pipe(err)) return 1;
        std::fflush(stdout);
        const pid_t p = fork();
        if (!p) {
            dup2(out[1], 1);
            dup2(err[1], 2);
            close(out[0]);
            close(err[0]);
            if (bits <= 8) small<CData>(hex, bits, depth, lsb, f, s, e, fill);
            else if (bits <= 16) small<SData>(hex, bits, depth, lsb, f, s, e, fill);
            else if (bits <= 32) small<IData>(hex, bits, depth, lsb, f, s, e, fill);
            else if (bits <= 64) small<QData>(hex, bits, depth, lsb, f, s, e, fill);
            else {
                const int n = VL_WORDS_I(bits);
                std::vector<EData> m(depth * n, fill ? ~0U : 0);
                if (fill) for (uint64_t i = 0; i < depth; ++i) m[i * n + n - 1] &= VL_MASK_E(bits);
                VL_READMEM_N(hex, bits, depth, lsb, f, m.data(), s, e);
                for (uint64_t i = 0; i < depth; ++i) {
                    std::printf(" ");
                    for (int j = n - 1; j >= 0; --j) std::printf("%08x", m[i * n + j]);
                }
            }
            std::fflush(stdout);
            _exit(0);
        }
        close(out[1]);
        close(err[1]);
        std::string text, said;
        char b[65536];
        ssize_t k;
        // the messages are short: the pipe holds them while the words are read
        while ((k = read(out[0], b, sizeof b)) > 0) text.append(b, k);
        while ((k = read(err[0], b, sizeof b)) > 0) said.append(b, k);
        close(out[0]);
        close(err[0]);
        int st;
        waitpid(p, &st, 0);
        const bool words = !text.empty() && text[0] == ' ' && WIFEXITED(st) && WEXITSTATUS(st) == 0;
        const bool shorter = (text + said).find("ended before specified final address") != std::string::npos;
        const size_t at = text.rfind('\n');
        if (words || (WIFEXITED(st) && WEXITSTATUS(st) == 0)) std::printf("ok %d%s\n", shorter, text.substr(at == std::string::npos ? 0 : at + 1).c_str());
        else std::printf("stop %d\n", shorter);
    }
}
