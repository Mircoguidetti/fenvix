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
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <list>
#include <map>
#include <set>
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

struct Name {
    FnxgName d;
    int entry = -1, words = 0;
};

struct Guscio;
std::vector<Guscio *> g_open;           // the wrappers with a table of names
bool g_hdl_linked = false;

struct Guscio {
    std::string chip, errore;
    // U3: see guscio_comune.h
    std::string path;
    std::map<std::string, Name> names;
    int (*moment)() = nullptr;
    int (*refresh)() = nullptr;
    void (*stop)(const char *) = nullptr;
    svScope scope = nullptr;
    std::vector<std::pair<int, std::pair<int, const uint16_t *>>> resets;       // (k, (entry, value)), see FnxgReset
    int (*covered)(int) = nullptr;
    std::map<int, int> copied;          // entry of a memory -> its copy in the wrapper module (fnxg_memories)
    int (*copy)(int, int, int, int) = nullptr;
    std::map<int, std::vector<uint16_t>> written;       // registers written by the bench since the last Vcycle
    std::vector<uint16_t> before, now;                  // the whole state before the last Vcycle; after it
    bool have_before = false, have_now = false;
    std::set<std::string> noted;        // the warnings of FnxgName::note that were given
    void *m = nullptr, *n = nullptr;
    std::vector<Porta> in, out;
    std::vector<uint16_t> parole;
    std::vector<std::vector<uint16_t>> prima;     // FNXG_RITARDO
    uint64_t vcycle = 0;
    bool x_ferma = false;
    ~Guscio() {
        for (size_t i = 0; i < g_open.size(); i++)
            if (g_open[i] == this) { g_open.erase(g_open.begin() + (long)i); break; }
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
        auto w = g->written.find(p.voce);
        if (w != g->written.end()) g->parole = w->second;       // an entry read from the picture does not show it yet
        else if (fnxn_leggi(g->n, g->m, p.voce, 0, g->parole.data())) {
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

// the whole state now: the picture of the last Vcycle and what the bench has written since
void picture(Guscio *g, std::vector<uint16_t> &out) {
    out.resize((size_t)fnxm_parole_stato(g->m));
    fnxm_stato(g->m, out.data());
    for (auto &w : g->written)
        memcpy(out.data() + fnxn_offset(g->n, w.first), w.second.data(), w.second.size() * sizeof(uint16_t));
}

std::string g_why;                      // reason of the last access that was not done

int no(const std::string &text) { g_why = text; return 0; }

// PATH, PATH[i], PATH[a:b] -> the name and the numbers; false if the brackets are not of this form. A name can have
// brackets of its own (generate blocks, escaped names), so the whole text is looked for first
bool split(const std::string &s, std::string &name, std::vector<std::string> &inside) {
    name = s;
    inside.clear();
    while (!name.empty() && name.back() == ']') {
        size_t a = name.rfind('[');
        if (a == std::string::npos || a == 0) return false;
        inside.insert(inside.begin(), name.substr(a + 1, name.size() - a - 2));
        name.resize(a);
    }
    return true;
}

bool number(const std::string &s, long &x) {
    char *end = nullptr;
    if (s.empty() || !(isdigit((unsigned char)s[0]) || (s[0] == '-' && s.size() > 1))) return false;
    x = strtol(s.c_str(), &end, 10);
    return !*end && x > -2147483647L && x < 2147483647L;
}

// a function of the wrapper module, in the scope of its instance
template <class F> auto in_scope(Guscio *g, F f) {
    svScope old = svSetScope(g->scope);
    auto x = f();
    svSetScope(old);
    return x;
}

// What the changes of the inputs and the edges of the clocks of one wrapper say to each other, in any order (see body() in
// multi_clock.py). Each change, tick (an edge that the engine runs) and step (an instant with edges) has a number, which the wrapper
// gives back with a `<=`: until it is back, the event is open and the blocks of the chip on that edge may not have run yet
struct Moves {
    struct Input { char kind; long edges; std::string name; int changes = 0; bool moved = false; };    // moved: changed after the last tick
    struct Clock { std::string name; long half, next; int level = 0; };
    std::vector<Input> inputs;
    std::vector<Clock> clocks;
    struct Given { bool open = false; int number = 0; };        // open: the chip took the values of the reset, and no tick has read it active yet
    std::vector<Given> given;           // for each reset
    std::string calendar, why;
    int ticks = 0, steps = 0;
    long now = -1, edges = -1;          // the base tick of the last step, and its edges: bit 2 * clock, + 1 if it falls

    int stop(const std::string &text) { why = text; return -1; }
    int race(const Input &x) {
        return stop("the input " + x.name + " changes with `=` at the same instant as an edge of a clock: the blocks of the chip would "
                    "read some the old and some the new value. Change it with `<=`, or at another moment (a C++ bench: in an eval of its own before the "
                    "edge). The same message comes for a clock made with `<=`");
    }
};
std::list<Moves> g_moves;
int following(int n) { return n == 0x7fffffff ? 1 : n + 1; }

}  // namespace

extern "C" {

// inputs: a letter (i: input; r: asynchronous reset; R: one that counts at time 0 too), the edges that read it (bits as in Moves::edges,
// -1: all), `:` and the name; clocks: NAME=PERIOD@PHASE
void *fnxg_moves(const char *inputs, const char *clocks) {
    g_moves.emplace_back();
    Moves &m = g_moves.back();
    std::istringstream a(inputs), b(clocks);
    for (std::string x; a >> x;) m.inputs.push_back({x[0], atol(x.c_str() + 1), x.substr(x.find(':') + 1)});
    for (std::string x; b >> x;) {
        size_t e = x.rfind('='), p = x.rfind('@');
        m.clocks.push_back({x.substr(0, e), atol(x.c_str() + e + 1) / 2, atol(x.c_str() + p + 1)});
    }
    m.calendar = clocks;
    return &m;
}

const char *fnxg_moves_why(void *m) { return ((Moves *)m)->why.c_str(); }

// input k changed; same: 1 if to the value of the last tick, + 2 at time 0 (there a bench gives its first values, in `initial` blocks
// that all end before an edge runs: the first tick saw this value if it is the same); ticks: the number that came back -> the number of the change
int fnxg_moves_change(void *mm, int k, int same, int ticks) {
    Moves &m = *(Moves *)mm;
    Moves::Input &x = m.inputs[k];
    bool first = same == 3 && m.ticks == 1 && x.kind != 'R';
    if (m.ticks != ticks && (x.edges & m.edges) && !first) return m.race(x);
    if ((same & 1) && m.ticks && x.moved && x.kind != 'i')
        return m.stop("the asynchronous reset " + x.name + " changes twice between two active edges of the clocks: the engine does not see a "
                      "pulse that no edge sees");
    x.moved = true;
    return x.changes = following(x.changes);
}

// before a tick: did input k change in this instant with `=`? changes: the number that came back; later: not at the first tick if it is at
// time 0, where a bench gives its first values
int fnxg_moves_open(void *mm, int k, int changes, int later) {
    Moves &m = *(Moves *)mm;
    Moves::Input &x = m.inputs[k];
    if (x.changes != changes && (x.edges & m.edges) && (later || x.kind == 'R')) return m.race(x);
    x.moved = false;
    return 0;
}

// does an edge of this instant read input k?
int fnxg_moves_reads(void *mm, int k) {
    Moves &m = *(Moves *)mm;
    return (m.inputs[k].edges & m.edges) != 0;
}

// the edge of reset k (input i) gave its values to the registers; sampled: the last tick read it active; ticks: the number that came back
// -> the number of this edge. Its race with a tick is also in fnxg_moves_change, but at time 0 Verilator does not run an `always @(edge x)`
// for what an `initial` changed, and it does run an `always @(posedge x)`
int fnxg_moves_reset(void *mm, int k, int i, int sampled, int ticks) {
    Moves &m = *(Moves *)mm;
    if (m.given.size() <= (size_t)k) m.given.resize(k + 1);
    Moves::Given &g = m.given[k];
    if (m.ticks != ticks && m.inputs[i].kind == 'R') return m.race(m.inputs[i]);
    if (!sampled || m.ticks == ticks) g.open = true;        // else a tick of this same instant read it active
    return g.number = following(g.number);
}

// before a tick: did reset k give its values in this same instant (number: the one that came back), or is it gone without a tick that read
// it, whatever the bench did in between (`#0`, one instant, no time at all)? Up to here the ports are the ones of the chip. Before the
// first tick the wrapper has its own rules for the second question
int fnxg_moves_gone(void *mm, int k, int i, int active, int number) {
    Moves &m = *(Moves *)mm;
    if (m.given.size() <= (size_t)k) return 0;
    Moves::Given &g = m.given[k];
    if (g.number != number && m.inputs[i].kind == 'R') return m.race(m.inputs[i]);
    bool open = g.open;
    g.open = false;
    if (!open || active || !m.ticks) return 0;
    return m.stop("an asynchronous reset was given and taken away with no active edge of the clocks in between: the engine does not see a pulse "
                  "that no edge sees");
}

int fnxg_moves_tick(void *mm) {
    Moves &m = *(Moves *)mm;
    return m.ticks = following(m.ticks);
}

// clock k goes to v; steps: the number that came back -> the number of the step
int fnxg_moves_edge(void *mm, int k, int v, int steps) {
    Moves &m = *(Moves *)mm;
    Moves::Clock &c = m.clocks[k];
    if (m.steps == steps) {
        if (c.next <= m.now)
            return m.stop("an edge of " + c.name + " after the `<=` of the other edges of the same instant (a clock made with `<=`): the chip would "
                          "read registers already updated");
        for (const Moves::Clock &x : m.clocks)
            if (x.next < c.next) return m.stop("the edges of the clocks are not in the order of --clock (" + m.calendar + "): " + c.name + " before " + x.name);
        m.now = c.next;
        m.edges = 0;
        for (size_t j = 0; j < m.clocks.size() && m.clocks.size() < 32; j++)
            if (m.clocks[j].next == m.now) m.edges |= 1L << (2 * j + m.clocks[j].level);
        if (m.clocks.size() >= 32) m.edges = -1;
        m.steps = following(m.steps);
    } else if (c.next != m.now) {
        return m.stop("two edges at the same instant that --clock puts at two moments, or two edges of one clock (" + c.name + "; " + m.calendar + ")");
    }
    if (v == c.level) return m.stop(c.name + " does not go from 0 to 1 at its first edge: every clock must start at 0");
    c.level = v;
    c.next += c.half;
    return m.steps;
}

// after the `<=` of a step: did every clock come?
int fnxg_moves_missing(void *mm, int steps) {
    Moves &m = *(Moves *)mm;
    for (const Moves::Clock &c : m.clocks)
        if (m.steps == steps && c.next <= m.now)
            return m.stop("an edge of " + c.name + " that --clock (" + m.calendar + ") puts at the same instant as another one did not come, or came "
                          "after the `<=` (a clock made with `<=`)");
    return 0;
}

void fnxg_hdl_linked() { g_hdl_linked = true; }

int fnxg_names(void *gg, const char *path, const FnxgName *names, int n, int (*moment)(), int (*refresh)(),
               void (*stop)(const char *)) {
    Guscio *g = (Guscio *)gg;
    if (!moment || !refresh || !stop) { g->errore = "the functions exported by the wrapper module are not linked"; return 1; }
    g->path = path; g->moment = moment; g->refresh = refresh; g->stop = stop;
    g->scope = svGetScope();
    for (int k = 0; k < n; k++) {
        Name x;
        x.d = names[k];
        x.entry = fnxn_trova_esatto(g->n, x.d.engine);
        int type = 0, w = 0, depth = 0;
        const char *nn = nullptr;
        if (x.entry >= 0) fnxn_descrivi(g->n, x.entry, &type, &w, &x.words, &depth, &nn);
        if (x.entry < 0 || type != (x.d.memory ? FNXN_MEM : FNXN_REG) || w != x.d.width ||
            (x.d.memory && depth != std::abs(x.d.first - x.d.last) + 1)) {
            g->errore = std::string("name ") + x.d.path + ": not the same in the .fnxm file";
            return 1;
        }
        if (!g->names.emplace(x.d.path, x).second) {
            g->errore = std::string("name ") + x.d.path + ": there are two in the table";
            return 1;
        }
    }
    g_open.push_back(g);
    return 0;
}

int fnxg_resets(void *gg, const FnxgReset *r, int (*covered)(int)) {
    Guscio *g = (Guscio *)gg;
    g->covered = covered;
    for (; r->k >= 0; r++) {
        int entry = fnxn_trova_esatto(g->n, r->engine), type = 0, w = 0, words, depth;
        const char *nn = nullptr;
        if (entry >= 0) fnxn_descrivi(g->n, entry, &type, &w, &words, &depth, &nn);
        if (entry < 0 || type != FNXN_REG || w != r->width) {
            g->errore = std::string("register ") + r->engine + " with an asynchronous reset: not the same in the .fnxm file";
            return 1;
        }
        g->resets.push_back({r->k, {entry, r->value}});
    }
    return 0;
}

int fnxg_memories(void *gg, const char *early, const char *const *copied, int (*copy)(int, int, int, int)) {
    Guscio *g = (Guscio *)gg;
    if (*early && fnxn_early(g->n, early)) { g->errore = fnxn_errore(g->n); return 1; }
    g->copy = copy;
    for (int k = 0; copied[k]; k++) {
        int entry = fnxn_trova_esatto(g->n, copied[k]);
        if (entry < 0 || !copy) { g->errore = std::string("memory ") + copied[k] + " of the wrapper: " + (copy ? "not in the .fnxm file" : "no function to write it"); return 1; }
        g->copied[entry] = k;
    }
    return 0;
}

int fnxg_reset(void *gg, int k) {
    Guscio *g = (Guscio *)gg;
    for (auto &r : g->resets) {
        if (r.first != k) continue;
        if (fnxn_scrivi(g->n, g->m, r.second.first, r.second.second)) { g->errore = fnxn_errore(g->n); return 1; }
        // the picture of the state is of the last step: like a write of the bench, this one is kept until the next
        int type, w, words, depth;
        const char *nn;
        fnxn_descrivi(g->n, r.second.first, &type, &w, &words, &depth, &nn);
        g->written[r.second.first].assign(r.second.second, r.second.second + words);
    }
    g->have_now = false;
    return 0;
}

int fnxg_hdl(int what, const char *path, svLogicVecVal *value, int limit, const char **why) {
    static std::string text;
    auto done = [&](int x) { text = g_why; *why = text.c_str(); return x; };
    g_why.clear();
    if (!path || !*path) return done(no("empty path"));
    const std::string p = path;
    Guscio *g = nullptr;
    for (auto *x : g_open)
        if (p.size() > x->path.size() && p.compare(0, x->path.size(), x->path) == 0 && p[x->path.size()] == '.' &&
            (!g || x->path.size() > g->path.size())) g = x;
    if (!g)
        return done(no(p + ": not inside a chip that the engine runs (made with genera.py --backdoor), or the simulation is before the `initial` or after "
                       "the `final` of its wrapper"));
    const std::string rest = p.substr(g->path.size() + 1);
    std::string name;
    std::vector<std::string> inside;
    auto it = g->names.find(rest);
    if (it == g->names.end()) {
        // the shortest cut of brackets that gives a name: `g[1].r[3]` is bit 3 of `g[1].r`
        if (split(rest, name, inside)) {
            std::string longer = name;
            for (size_t k = 0; k <= inside.size(); k++) {
                auto j = g->names.find(longer);
                if (j != g->names.end()) { it = j; inside.erase(inside.begin(), inside.begin() + (long)k); break; }
                if (k < inside.size()) longer += "[" + inside[k] + "]";
            }
        }
    }
    if (what == FNXG_FORCE || what == FNXG_RELEASE) {
        no(p + ": force and release are not possible on a chip that the engine runs");
        std::string t = g_why;
        in_scope(g, [&] { g->stop(t.c_str()); return 0; });
        g_why = t;
        return done(0);
    }
    if (it == g->names.end())
        return done(no(p + ": not a register or a memory of the engine (a wire, a port, a register that the translation "
                           "removed because it is always a constant, or a wrong name)"));
    const Name &x = it->second;
    const FnxgName &d = x.d;
    long entry = 0;
    if (d.memory) {
        if (inside.empty()) return what == FNXG_CHECK ? done(1) : done(no(p + ": a whole memory, give one word: [index]"));
        long i;
        if (!number(inside[0], i) || i < std::min(d.first, d.last) || i > std::max(d.first, d.last))
            return done(no(p + ": the index of the memory must be a number from " + std::to_string(d.first) + " to " +
                           std::to_string(d.last)));
        entry = d.reversed ? d.last - i : i - std::min(d.first, d.last);
        if (entry < 0) entry = -entry;
        inside.erase(inside.begin());
    }
    // the bits: low .. low + width - 1 of the register
    long low = 0, width = d.width;
    if (inside.size() > 1) return done(no(p + ": more than one bit or slice"));
    if (inside.size() == 1) {
        long a, b;
        size_t c = inside[0].find(':');
        bool ok = c == std::string::npos ? number(inside[0], a) && number(inside[0], b)
                                         : number(inside[0].substr(0, c), a) && number(inside[0].substr(c + 1), b);
        bool down = d.left >= d.right;
        if (d.left < 0 && d.right < 0) return done(no(p + ": bits of this register cannot be chosen (not a simple range)"));
        if (!ok || std::min(a, b) < std::min(d.left, d.right) || std::max(a, b) > std::max(d.left, d.right) ||
            (a != b && (a > b) != down))
            return done(no(p + ": bits outside the range [" + std::to_string(d.left) + ":" + std::to_string(d.right) + "]"));
        low = down ? b - d.right : d.right - b;
        width = std::labs(a - b) + 1;
    }
    if (what == FNXG_CHECK) return done(1);
    if (!value) return done(no(p + ": no value"));
    if (width > limit)
        return done(no(p + ": " + std::to_string(width) + " bits, the bench gives room for " + std::to_string(limit) +
                       " (+define+UVM_HDL_MAX_WIDTH=<value>)"));
    int moment = in_scope(g, g->moment);
    std::vector<uint16_t> v((size_t)x.words);
    if (moment == 2 && !d.blocking) {
        if (!g->have_before) return done(no(p + ": the state before this edge was not kept"));
        memcpy(v.data(), g->before.data() + fnxn_offset(g->n, x.entry) + entry * x.words, v.size() * sizeof(uint16_t));
    } else if (d.memory) {
        if (!g->have_now) { picture(g, g->now); g->have_now = true; }
        memcpy(v.data(), g->now.data() + fnxn_offset(g->n, x.entry) + entry * x.words, v.size() * sizeof(uint16_t));
    } else if (g->written.count(x.entry)) v = g->written[x.entry];
    else if (fnxn_leggi(g->n, g->m, x.entry, 0, v.data())) return done(no(fnxn_errore(g->n)));
    if (what == FNXG_READ) {
        // the bits of `value` above the width are left as they are, as uvm_hdl_verilator.c does
        for (long c = 0; c < (width + 31) / 32; c++) value[c].aval = value[c].bval = 0;
        for (long i = 0; i < width; i++)
            if (v[(size_t)(low + i) / 16] >> ((low + i) % 16) & 1) value[i / 32].aval |= 1u << (i % 32);
        return done(1);
    }
    if (d.no_write) return done(no(p + ": this " + (d.memory ? "memory" : "register") + " can be read but not written: " + d.no_write));
    if (moment)
        return done(no(p + ": written at an edge of the clock, before the registers are updated: the chip would mix old and "
                           "new values there. Write it after the update or at another moment, for example one time unit after the falling edge"));
    for (auto &r : g->resets)
        if (r.second.first == x.entry && in_scope(g, [&] { return g->covered(r.first); }))
            return done(no(p + ": written while its asynchronous reset is active: the next step of the engine would put the reset value over it. "
                               "Write it after the reset"));
    for (long i = 0; i < width; i++) {
        uint32_t bit = 1u << (i % 32);
        if (value[i / 32].bval & bit) return done(no(p + ": X or Z in the value, the engine has only 0 and 1"));
        uint16_t &w = v[(size_t)(low + i) / 16];
        uint16_t one = (uint16_t)(1u << ((low + i) % 16));
        w = (uint16_t)(value[i / 32].aval & bit ? w | one : w & ~one);
    }
    if (d.memory) {
        if (fnxn_scrivi_parola(g->n, g->m, x.entry, entry, v.data())) return done(no(p + ": " + fnxn_errore(g->n)));
        memcpy(g->now.data() + fnxn_offset(g->n, x.entry) + entry * x.words, v.data(), v.size() * sizeof(uint16_t));       // the rest of the picture is still right
        auto c = g->copied.find(x.entry);
        for (int k = (d.width + 31) / 32; c != g->copied.end() && k-- > 0;) {
            uint32_t part = v[(size_t)2 * k] | (2 * k + 1 < x.words ? (uint32_t)v[(size_t)2 * k + 1] << 16 : 0);
            in_scope(g, [&] { return g->copy(c->second, (int)entry, k, (int)part); });
        }
    } else {
        if (fnxn_scrivi(g->n, g->m, x.entry, v.data())) return done(no(fnxn_errore(g->n)));
        g->written[x.entry] = v;
        g->have_now = false;
    }
    if (in_scope(g, g->refresh)) return done(no(p + ": " + g->errore));
    std::stringstream notes(d.note ? d.note : "");
    for (std::string x; std::getline(notes, x);)
        if (g->noted.insert(x).second) {
            if (x.rfind("whole chip: ", 0)) g_why += (g_why.empty() ? p + ": " : "; ") + x;
            else fprintf(stderr, "guscio %s: WARNING, first write from outside (%s): %s\n", g->chip.c_str(), p.c_str(), x.c_str());
        }
    return done(1);
}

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
    if (g_hdl_linked && !g->names.empty()) {     // a bench can read the registers between the edge and the `<=`
        picture(g, g->before);
        g->have_before = true;
    }
    if (fnxm_vcycle(g->m)) {
        g->errore = "Vcycle " + std::to_string(g->vcycle) + ": " + fnxm_errore(g->m);
        return 1;
    }
    g->vcycle++;
    g->written.clear();
    g->have_now = false;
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
