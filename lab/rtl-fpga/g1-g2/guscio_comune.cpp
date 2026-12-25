// G1 (PIANO-v4 fase 5): parte C++ comune del guscio generato da genera.py. Sta fra la DPI-C del modulo SystemVerilog
// generato e il modello del motore (fase2/modello/motore.cpp, usato da fuori come libreria, non cambiato); i nomi delle
// porte si cercano con G2 (nomi.cpp). Solo svdpi.h dello standard IEEE 1800, niente di proprio di Verilator.
//
// Un guscio aperto = un'istanza del chip: un modello del motore suo e la sua tabella dei nomi (più istanze dello stesso
// chip nello stesso banco hanno ognuna il suo stato).
// A ogni fronte di salita del clock il modulo SV chiama fnxg_ciclo con il valore delle porte di ingresso: il guscio le
// scrive nel motore (ogni parola da 16 bit, in tutti i suoi posti), fa un Vcycle e legge le uscite. Un'uscita del
// guscio è il valore di un registro del chip (`out NOME %r` con %r registro nel FNX-IR): dopo il Vcycle il registro ha
// il valore DOPO il fronte, quello che il chip mostra sulla porta dopo il fronte. Le uscite che non sono registri
// (dipendono da ingressi dello stesso ciclo o sono fili) sono G3: genera.py si ferma, o le lascia a X se gli si dice
// di farlo (--senza).
// Valori X o Z sulle porte di ingresso: il motore non ha X; il guscio li scrive come 0, li conta e li dice alla
// chiusura; con +FNXG_X_FERMA si ferma al primo (deciso da Claude, da rivedere).
// Con -DFNXG_ROTTO (solo per le prove) al Vcycle 5 il bit più alto dell'uscita più larga è invertito: la prova del
// guscio lo deve vedere. Con -DFNXG_RITARDO le uscite sono quelle del Vcycle prima (un ciclo in ritardo, come
// GUSCIO_ROTTO di G0).
#include "guscio_comune.h"

#include <cstdint>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>

#include "nomi.h"

extern "C" {
void *fnxm_carica_images(const char *testo);
const char *fnxm_errore_caricamento();
void fnxm_libera(void *m);
int fnxm_vcycle(void *m);
const char *fnxm_errore(void *m);
long fnxm_parole_stato(void *m);
void fnxm_stato(void *m, uint16_t *out);
}

namespace {

struct Porta {
    std::string nome;
    int w = 0, np = 0, voce = -1;
    bool da_foto = false;
    long x_visti = 0;
};

struct Guscio {
    std::string chip, errore;
    void *m = nullptr, *n = nullptr;
    std::vector<Porta> in, out;
    std::vector<uint16_t> parole;
    std::vector<std::vector<uint16_t>> prima;     // FNXG_RITARDO
    uint64_t vcycle = 0;
    bool x_ferma = false;
    ~Guscio() {
        if (m) fnxm_libera(m);
        if (n) fnxn_libera(n);
    }
};

std::string g_errore;    // errore dell'apertura (prima che ci sia un guscio)

// sha256 del testo del file .fnxm: il modulo generato porta quello del suo file, così un .fnxm di un altro chip o di
// un'altra compilazione non si carica in silenzio. Implementazione piccola, FIPS 180-4.
std::string sha256(const std::string &s) {
    static const uint32_t K[64] = {
        0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5, 0xd807aa98,
        0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
        0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da, 0x983e5152, 0xa831c66d, 0xb00327c8,
        0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
        0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819,
        0xd6990624, 0xf40e3585, 0x106aa070, 0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
        0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7,
        0xc67178f2};
    uint32_t h[8] = {0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19};
    std::string d = s;
    uint64_t bit = (uint64_t)s.size() * 8;
    d.push_back((char)0x80);
    while (d.size() % 64 != 56) d.push_back(0);
    for (int i = 7; i >= 0; i--) d.push_back((char)(bit >> (8 * i)));
    auto rot = [](uint32_t x, int r) { return (x >> r) | (x << (32 - r)); };
    for (size_t b = 0; b < d.size(); b += 64) {
        uint32_t w[64];
        for (int i = 0; i < 16; i++)
            w[i] = (uint32_t)(uint8_t)d[b + 4 * i] << 24 | (uint32_t)(uint8_t)d[b + 4 * i + 1] << 16 |
                   (uint32_t)(uint8_t)d[b + 4 * i + 2] << 8 | (uint32_t)(uint8_t)d[b + 4 * i + 3];
        for (int i = 16; i < 64; i++) {
            uint32_t s0 = rot(w[i - 15], 7) ^ rot(w[i - 15], 18) ^ (w[i - 15] >> 3);
            uint32_t s1 = rot(w[i - 2], 17) ^ rot(w[i - 2], 19) ^ (w[i - 2] >> 10);
            w[i] = w[i - 16] + s0 + w[i - 7] + s1;
        }
        uint32_t a = h[0], bb = h[1], c = h[2], dd = h[3], e = h[4], f = h[5], g = h[6], hh = h[7];
        for (int i = 0; i < 64; i++) {
            uint32_t t1 = hh + (rot(e, 6) ^ rot(e, 11) ^ rot(e, 25)) + ((e & f) ^ (~e & g)) + K[i] + w[i];
            uint32_t t2 = (rot(a, 2) ^ rot(a, 13) ^ rot(a, 22)) + ((a & bb) ^ (a & c) ^ (bb & c));
            hh = g; g = f; f = e; e = dd + t1; dd = c; c = bb; bb = a; a = t1 + t2;
        }
        h[0] += a; h[1] += bb; h[2] += c; h[3] += dd; h[4] += e; h[5] += f; h[6] += g; h[7] += hh;
    }
    char out[65];
    for (int i = 0; i < 8; i++) snprintf(out + 8 * i, 9, "%08x", h[i]);
    return std::string(out, 64);
}

bool trova(Guscio *g, Porta &p, const char *nome, int w, int tipo_atteso) {
    p.nome = nome; p.w = w;
    // nomi esatti del FNX-IR, ognuno nel suo elenco (nessun cambio dei `.`: revisione gstack del giro 2, B1)
    int i = tipo_atteso == FNXN_IN ? fnxn_trova_in(g->n, nome) : tipo_atteso == FNXN_OUT ? fnxn_trova_out(g->n, nome)
                                                                                  : fnxn_trova_esatto(g->n, nome);
    if (i < 0) { g->errore = std::string("porta ") + nome + ": " + fnxn_errore(g->n); return false; }
    int tipo, ww, np, prof;
    const char *nn;
    fnxn_descrivi(g->n, i, &tipo, &ww, &np, &prof, &nn);
    if (tipo != tipo_atteso || ww != w) {
        g->errore = std::string("porta ") + nome + ": nel file .fnxm è di tipo " + std::to_string(tipo) +
                    " e larga " + std::to_string(ww) + ", il guscio la vuole di tipo " + std::to_string(tipo_atteso) +
                    " e larga " + std::to_string(w);
        return false;
    }
    p.voce = i; p.np = np; p.da_foto = fnxn_da_foto(g->n, i);
    return true;
}

bool leggi_uscite(Guscio *g, svBitVecVal **o) {
    for (size_t k = 0; k < g->out.size(); k++) {
        Porta &p = g->out[k];
        g->parole.assign((size_t)p.np, 0);
        if (fnxn_leggi(g->n, g->m, p.voce, 0, g->parole.data())) {
            g->errore = "uscita " + p.nome + ": " + fnxn_errore(g->n);
            return false;
        }
#if defined(FNXG_RITARDO)
        if (g->prima.size() < g->out.size()) g->prima.resize(g->out.size(), std::vector<uint16_t>((size_t)0));
        std::vector<uint16_t> ora = g->parole;
        if (!g->prima[k].empty()) g->parole = g->prima[k];
        g->prima[k] = ora;
#endif
#if defined(FNXG_ROTTO)
        if (g->vcycle == 5) {
            size_t piu_larga = 0;
            for (size_t j = 0; j < g->out.size(); j++) if (g->out[j].w > g->out[piu_larga].w) piu_larga = j;
            if (k == piu_larga) g->parole[(size_t)(p.w - 1) / 16] ^= (uint16_t)(1u << ((p.w - 1) % 16));
        }
#endif
        int pezzi = (p.w + 31) / 32;
        for (int c = 0; c < pezzi; c++) {
            uint32_t v = g->parole[(size_t)2 * c];
            if (2 * c + 1 < p.np) v |= (uint32_t)g->parole[(size_t)2 * c + 1] << 16;
            o[k][c] = v;
        }
    }
    return true;
}

}  // namespace

extern "C" {

void *fnxg_apri(const char *file, const char *chip, const char *sha_atteso, int n_in, const char *const *nomi_in,
                const int *w_in, int n_out, const char *const *nomi_out, const int *w_out, const int *tipo_out) {
    std::ifstream f(file);
    if (!f) { g_errore = std::string("non apro ") + file; return nullptr; }
    std::stringstream s;
    s << f.rdbuf();
    std::string testo = s.str();
    std::string sha = sha256(testo);
    if (sha != sha_atteso) {
        g_errore = std::string(file) + ": non è il file .fnxm da cui è stato generato il guscio di " + chip +
                   " (sha256 " + sha + ", atteso " + sha_atteso + ")";
        return nullptr;
    }
    Guscio *g = new Guscio;
    g->chip = chip;
    g->m = fnxm_carica_images(testo.c_str());    // il contenuto iniziale delle memorie, se c'è, è nel file
    if (!g->m) { g_errore = fnxm_errore_caricamento(); delete g; return nullptr; }
    g->n = fnxn_carica(testo.c_str());
    if (!g->n) { g_errore = fnxn_errore_caricamento(); delete g; return nullptr; }
    g->in.resize((size_t)n_in);
    g->out.resize((size_t)n_out);
    for (int i = 0; i < n_in; i++)
        if (!trova(g, g->in[(size_t)i], nomi_in[i], w_in[i], FNXN_IN)) { g_errore = g->errore; delete g; return nullptr; }
    for (int i = 0; i < n_out; i++)
        if (!trova(g, g->out[(size_t)i], nomi_out[i], w_out[i], tipo_out[i])) {
            g_errore = g->errore; delete g; return nullptr;
        }
    return g;
}

const char *fnxg_errore(void *gg) { return gg ? ((Guscio *)gg)->errore.c_str() : g_errore.c_str(); }

void fnxg_x_ferma(void *gg, int si) { ((Guscio *)gg)->x_ferma = si != 0; }

int fnxg_iniziali(void *gg, svBitVecVal **o) { return leggi_uscite((Guscio *)gg, o) ? 0 : 1; }

int fnxg_ciclo(void *gg, const svLogicVecVal *const *in, svBitVecVal **o) {
    Guscio *g = (Guscio *)gg;
    for (size_t k = 0; k < g->in.size(); k++) {
        Porta &p = g->in[k];
        g->parole.assign((size_t)p.np, 0);
        bool x = false;
        for (int j = 0; j < p.np; j++) {
            const svLogicVecVal &c = in[k][j / 2];
            int sh = 16 * (j % 2);
            uint32_t a = c.aval >> sh, b = c.bval >> sh;
            uint32_t mask = 0xFFFF;
            if (j == p.np - 1 && p.w % 16) mask = (1u << (p.w % 16)) - 1;
            if (b & mask) x = true;
            g->parole[(size_t)j] = (uint16_t)(a & ~b & mask);
        }
        if (x) {
            if (g->x_ferma) {
                g->errore = "ingresso " + p.nome + ": X o Z al Vcycle " + std::to_string(g->vcycle) +
                            " (il motore non ha X; +FNXG_X_FERMA)";
                return 1;
            }
            p.x_visti++;
        }
        if (fnxn_scrivi(g->n, g->m, p.voce, g->parole.data())) {
            g->errore = "ingresso " + p.nome + ": " + fnxn_errore(g->n);
            return 1;
        }
    }
    if (fnxm_vcycle(g->m)) {
        g->errore = "Vcycle " + std::to_string(g->vcycle) + ": " + fnxm_errore(g->m);
        return 1;
    }
    g->vcycle++;
    return leggi_uscite(g, o) ? 0 : 1;
}

void fnxg_chiudi(void *gg) {
    Guscio *g = (Guscio *)gg;
    if (!g) return;
    std::string x;
    for (auto &p : g->in)
        if (p.x_visti) x += " " + p.nome + " (" + std::to_string(p.x_visti) + " Vcycle)";
    fprintf(stderr, "guscio %s: %llu Vcycle%s%s\n", g->chip.c_str(), (unsigned long long)g->vcycle,
            x.empty() ? "" : "; ingressi con X o Z scritti come 0:", x.c_str());
    delete g;
}

}  // extern "C"
