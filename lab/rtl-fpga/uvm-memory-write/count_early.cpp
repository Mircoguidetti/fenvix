// For random_memory.py: how many registers of reads done one cycle before the program has, and how many writes of a word by name changed one of them.
// Linked with -Wl,--wrap=fnxn_scrivi_parola, so the code under test is the one of the product.
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>
#include "nomi.h"

extern "C" int __real_fnxn_scrivi_parola(void *n, void *m, int i, long entry, const uint16_t *words);

namespace {
struct Count {
    std::vector<int> early;
    long writes = 0, refused = 0, changed = 0;
    bool known = false;
    ~Count() { fprintf(stderr, "EARLY %zu registers of early reads, %ld words written, %ld refused, %ld changed one of those registers\n", early.size(), writes, refused, changed); }
} count;

std::vector<uint16_t> now(void *n, void *m) {
    std::vector<uint16_t> all;
    for (int i : count.early) {
        int type, w, words, depth;
        const char *name;
        fnxn_descrivi(n, i, &type, &w, &words, &depth, &name);
        std::vector<uint16_t> x((size_t)words);
        fnxn_leggi(n, m, i, 0, x.data());
        all.insert(all.end(), x.begin(), x.end());
    }
    return all;
}
}  // namespace

extern "C" int __wrap_fnxn_scrivi_parola(void *n, void *m, int i, long entry, const uint16_t *words) {
    if (!count.known)
        for (int k = 0; k < fnxn_quanti(n); k++) {
            int type, w, parts, depth;
            const char *name;
            fnxn_descrivi(n, k, &type, &w, &parts, &depth, &name);
            if (type == FNXN_REG && strncmp(name, "anticipa/", 9) == 0) count.early.push_back(k);
        }
    count.known = true;
    std::vector<uint16_t> before = now(n, m);
    int bad = __real_fnxn_scrivi_parola(n, m, i, entry, words);
    count.writes++;
    count.refused += bad != 0;
    count.changed += now(n, m) != before;
    return bad;
}
