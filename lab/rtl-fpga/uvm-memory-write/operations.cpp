// For prova_operations.py: the operations of g1-g2/nomi.cpp, one a line: NAME WIDTH NUMBER (WIDTH HEX)... -> HEX
#include "../g1-g2/nomi.cpp"
#include <cstdio>
#include <iostream>

static Bits from_hex(int w, const std::string &hex) {
    Bits x(w);
    for (size_t k = 0; k < hex.size(); k++) {
        int d = (int)strtol(std::string(1, hex[hex.size() - 1 - k]).c_str(), nullptr, 16);
        for (int b = 0; b < 4; b++) if (d >> b & 1) x.put((long)(4 * k + b));
    }
    return x;
}

int main() {
    for (std::string line; std::getline(std::cin, line);) {
        std::istringstream s(line);
        std::string op, hex;
        int w, v;
        long number;
        s >> op >> w >> number;
        std::vector<Bits> values;
        while (s >> v >> hex) values.push_back(from_hex(v, hex));
        std::vector<const Bits *> args;
        for (auto &x : values) args.push_back(&x);
        Bits r = operation(op, w, args, number);
        for (size_t k = r.x.size(); k-- > 0;) printf("%08x", r.x[k]);
        puts("");
    }
}
