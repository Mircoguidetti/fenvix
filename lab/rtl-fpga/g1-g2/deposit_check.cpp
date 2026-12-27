// U3: which registers of a chip can a bench write from outside? The chip in Verilator, twice (what is X there is 0 in one and
// 1 in the other: only the bits where the two agree are compared), and the engine run together with random inputs; one
// register at a time is written in all three with random values, and all the registers, the memories and the outputs are
// compared after each edge. deposit_check.py builds the two libraries (fase1/banco/verilator.py) and writes the input.
// A register whose write gives another value is "bad". A difference without a write stops the check.
// Usage: deposit_check SPEC      the lines of SPEC: see main(); prints NAME, WORD, BAD, STOP and DONE lines
#include <dlfcn.h>
#include <unistd.h>

#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <iostream>
#include <map>
#include <memory>
#include <random>
#include <sstream>
#include <string>
#include <vector>

#include "nomi.h"
#include "vpi_user.h"

extern "C" {
void *fnxm_carica_images(const char *text);
const char *fnxm_errore_caricamento();
void fnxm_libera(void *m);
int fnxm_vcycle(void *m);
const char *fnxm_errore(void *m);
long fnxm_parole_stato(void *m);
void fnxm_stato(void *m, uint16_t *out);
}

typedef std::vector<uint32_t> Bits;
struct Port { std::string name; int w, entry; bool reset; int active; };       // active: the value of a reset, -1 if not known
// a chip with more clocks or asynchronous resets (multi_clock.py): the clock port `place` of the library, its period and phase (0, 0:
// no register uses it), and which of its edges are a step of the engine
struct Clock { int place; long period, phase; bool rise, fall; };
struct Reg { std::string vpi, engine; int w, entry, words; long offset; bool bad = false; int reset; };       // reset: the input that
                                        // is its active-high asynchronous reset, or -1
struct Mem { std::string vpi, engine; int w, depth, reversed; bool bad; int entry, words; long offset; };       // bad: no word of it is written

struct Chip {       // one library of fase1/banco/vlib.cpp
    void *lib;
    int (*create)(int), (*put)(int, const uint32_t *), (*get)(int, uint32_t *);
    void (*eval)(), (*close)();
    decltype(&vpi_handle_by_name) by_name;
    decltype(&vpi_handle_by_index) by_index;
    decltype(&vpi_get_value) get_value;
    decltype(&vpi_put_value) put_value;
    decltype(&vpi_handle) handle;
    decltype(&vpi_get) prop;
    int ones;
    std::vector<vpiHandle> regs;
    std::vector<std::vector<vpiHandle>> mems;
    template <class F> void sym(F &f, const char *n) {
        f = (F)dlsym(lib, n);
        if (!f) { printf("STOP no %s in the library\n", n); exit(1); }
    }
    Chip(const std::string &so, int o) : ones(o) {
        lib = dlopen(so.c_str(), RTLD_NOW | RTLD_LOCAL);
        if (!lib) { printf("STOP %s\n", dlerror()); exit(1); }
        sym(create, "vl_crea"); sym(put, "vl_metti_porta"); sym(get, "vl_prendi_porta"); sym(eval, "vl_valuta"); sym(close, "vl_chiudi");
        sym(by_name, "vpi_handle_by_name"); sym(by_index, "vpi_handle_by_index"); sym(get_value, "vpi_get_value");
        sym(put_value, "vpi_put_value"); sym(handle, "vpi_handle"); sym(prop, "vpi_get");
    }
    Bits read(vpiHandle h, int w) {
        s_vpi_value v;
        v.format = vpiVectorVal;
        get_value(h, &v);
        Bits x((size_t)(w + 31) / 32);
        for (size_t k = 0; k < x.size(); k++) x[k] = v.value.vector[k].aval;
        if (w % 32) x.back() &= (1u << (w % 32)) - 1;
        return x;
    }
    void write(vpiHandle h, const Bits &x) {
        std::vector<s_vpi_vecval> y(x.size());
        for (size_t k = 0; k < x.size(); k++) y[k] = {(decltype(y[k].aval))x[k], 0};
        s_vpi_value v;
        v.format = vpiVectorVal;
        v.value.vector = y.data();
        s_vpi_time t = {vpiSimTime, 0, 0, 0.0};
        put_value(h, &v, &t, vpiNoDelay);
        eval();
    }
    void clock(uint32_t x) { put(0, &x); eval(); }
};

struct Rig {
    std::string text;
    std::vector<Port> in, out;
    std::vector<Clock> clocks;
    std::vector<uint32_t> last;         // the first word of each input in the last cycle
    long now = -1;
    std::vector<Reg> regs;
    std::vector<Mem> mems;
    std::unique_ptr<Chip> chip[2];
    void *names = nullptr, *engine = nullptr;
    std::mt19937_64 rnd;
    std::vector<uint16_t> state;
    long cycles = 0, restarts = 0, compared = 0;

    void start(bool first) {
        for (auto &c : chip) {
            if (!first) c->close();
            c->create(c->ones);
            uint32_t zero = 0;
            for (auto &k : clocks) c->put(k.place, &zero);
            if (clocks.empty()) c->clock(0); else c->eval();
            now = -1;
            c->regs.clear(); c->mems.clear();
            for (auto &r : regs) {
                vpiHandle h = c->by_name((PLI_BYTE8 *)r.vpi.c_str(), nullptr);
                if (!h) { printf("STOP %s not found with VPI\n", r.vpi.c_str()); exit(1); }
                c->regs.push_back(h);
            }
            for (auto &m : mems) {
                vpiHandle h = c->by_name((PLI_BYTE8 *)m.vpi.c_str(), nullptr);
                if (!h) { printf("STOP %s not found with VPI\n", m.vpi.c_str()); exit(1); }
                c->mems.push_back({h});
            }
        }
        if (engine) fnxm_libera(engine);
        engine = fnxm_carica_images(text.c_str());
        if (!engine) { printf("STOP %s\n", fnxm_errore_caricamento()); exit(1); }
        state.resize((size_t)fnxm_parole_stato(engine));
    }
    Bits random(int w) {
        Bits x((size_t)(w + 31) / 32);
        for (auto &y : x) y = (uint32_t)rnd();
        if (w % 32) x.back() &= (1u << (w % 32)) - 1;
        return x;
    }
    static std::vector<uint16_t> words(const Bits &x, int n) {
        std::vector<uint16_t> y((size_t)n);
        for (int k = 0; k < n; k++) y[(size_t)k] = (uint16_t)(x[(size_t)k / 2] >> (16 * (k % 2)));
        return y;
    }
    static std::string hex(const Bits &x) {
        std::string s;
        char b[9];
        for (size_t k = x.size(); k-- > 0;) { snprintf(b, sizeof b, k + 1 == x.size() ? "%x" : "%08x", x[k]); s += b; }
        return s;
    }
    // "" or the first difference; the bits where the two chips differ are not compared
    std::string differs(const std::string &what, const Bits &a, const Bits &b, const uint16_t *e, int n) {
        for (int k = 0; k < n; k++) {
            uint16_t x = (uint16_t)(a[(size_t)k / 2] >> (16 * (k % 2))), y = (uint16_t)(b[(size_t)k / 2] >> (16 * (k % 2)));
            compared++;
            if ((x ^ e[k]) & (uint16_t)~(x ^ y)) {
                Bits z(a.size());
                for (int j = 0; j < n; j++) z[(size_t)j / 2] |= (uint32_t)e[j] << (16 * (j % 2));
                return what + ": chip " + hex(a) + ", engine " + hex(z);
            }
        }
        return "";
    }
    static int level(const Clock &k, long t) { return k.period && t >= k.phase && (t - k.phase) % k.period < k.period / 2; }
    bool active(long t) {
        for (auto &k : clocks) {
            int a = level(k, t - 1), b = level(k, t);
            if ((k.rise && !a && b) || (k.fall && a && !b)) return true;
        }
        return false;
    }
    void levels(Chip &c, long t) {      // all the edges of an instant in one eval
        for (auto &k : clocks) { uint32_t x = (uint32_t)level(k, t); c.put(k.place, &x); }
        c.eval();
    }
    std::string cycle(const std::map<int, uint32_t> &reset) {
        if (!clocks.empty())
            for (now++; !active(now); now++)
                for (auto &c : chip) levels(*c, now);
        last.resize(in.size());
        for (size_t k = 0; k < in.size(); k++) {
            auto r = reset.find((int)k);
            Bits x = r != reset.end() ? Bits{r->second} : random(in[k].w);
            last[k] = x[0];
            for (auto &c : chip) c->put((int)k + 1, x.data());
            if (in[k].entry >= 0 && fnxn_scrivi(names, engine, in[k].entry, words(x, (in[k].w + 15) / 16).data())) return fnxn_errore(names);
        }
        std::vector<Bits> o[2];
        for (int j = 0; j < 2; j++) {
            if (clocks.empty()) chip[j]->clock(0); else chip[j]->eval();
            for (size_t k = 0; k < out.size(); k++) {
                Bits x((size_t)(out[k].w + 31) / 32 + 1);
                chip[j]->get((int)k, x.data());
                o[j].push_back(x);
            }
            if (clocks.empty()) { chip[j]->clock(1); chip[j]->clock(0); } else levels(*chip[j], now);
        }
        if (fnxm_vcycle(engine)) return std::string("the engine stops: ") + fnxm_errore(engine);
        cycles++;
        fnxm_stato(engine, state.data());
        std::string d;
        for (size_t k = 0; k < out.size() && d.empty(); k++)
            if (out[k].entry >= 0)
                d = differs("output " + out[k].name, o[0][k], o[1][k], state.data() + fnxn_offset(names, out[k].entry), (out[k].w + 15) / 16);
        for (size_t k = 0; k < regs.size() && d.empty(); k++)
            d = differs("register " + regs[k].engine, chip[0]->read(chip[0]->regs[k], regs[k].w), chip[1]->read(chip[1]->regs[k], regs[k].w),
                        state.data() + regs[k].offset, regs[k].words);
        return d;
    }
    std::string memories() {
        std::string d;
        for (size_t k = 0; k < mems.size() && d.empty(); k++) {
            for (int j = 0; j < 2; j++) {
                auto &h = chip[j]->mems[k];
                if (h.size() == 1) {
                    int l = 0, r = 0;
                    range(*chip[j], h[0], l, r);
                    for (int i = 0; i < mems[k].depth; i++) h.push_back(chip[j]->by_index(h[0], std::min(l, r) + i));
                }
            }
            for (int i = 0; i < mems[k].depth && d.empty(); i++) {
                int at = mems[k].reversed ? mems[k].depth - 1 - i : i;
                d = differs("memory " + mems[k].engine + " word " + std::to_string(i), chip[0]->read(chip[0]->mems[k][(size_t)i + 1], mems[k].w),
                            chip[1]->read(chip[1]->mems[k][(size_t)i + 1], mems[k].w), state.data() + mems[k].offset + (long)at * mems[k].words, mems[k].words);
            }
        }
        return d;
    }
    static int integer(Chip &c, vpiHandle h, int what) {
        vpiHandle x = c.handle(what, h);
        if (!x) return -1;
        s_vpi_value v;
        v.format = vpiIntVal;
        c.get_value(x, &v);
        return v.value.integer;
    }
    static void range(Chip &c, vpiHandle h, int &l, int &r) { l = integer(c, h, vpiLeftRange); r = integer(c, h, vpiRightRange); }
};

int main(int argc, char **argv) {
    Rig g;
    std::ifstream f(argc > 1 ? argv[1] : "");
    std::string line, so[2], fnxm, early;
    long rounds = 4, plain = 300;
    int writes = 8;
    while (std::getline(f, line)) {     // fields separated by tabs: a name can have spaces
        std::vector<std::string> x;
        std::stringstream s(line);
        for (std::string y; std::getline(s, y, '\t');) x.push_back(y);
        if (x.empty()) continue;
        if (x[0] == "SO") { so[0] = x[1]; so[1] = x[2]; }
        else if (x[0] == "FNXM") fnxm = x[1];
        else if (x[0] == "SEED") g.rnd.seed(std::stoull(x[1]));
        else if (x[0] == "ROUNDS") { rounds = std::stol(x[1]); writes = std::stoi(x[2]); plain = std::stol(x[3]); }
        else if (x[0] == "IN") g.in.push_back({x[1], std::stoi(x[2]), -1, x[3] == "1", x.size() > 4 ? std::stoi(x[4]) : -1});
        else if (x[0] == "OUT") g.out.push_back({x[1], std::stoi(x[2]), -1, false, -1});
        else if (x[0] == "CLOCK") g.clocks.push_back({std::stoi(x[1]), std::stol(x[2]), std::stol(x[3]), x[4] == "1", x[5] == "1"});
        else if (x[0] == "REG") g.regs.push_back({x[1], x[2], std::stoi(x[3]), -1, 0, 0, x[4] == "1", x.size() > 5 ? std::stoi(x[5]) : -1});
        else if (x[0] == "MEM") g.mems.push_back({x[1], x[2], std::stoi(x[3]), std::stoi(x[4]), std::stoi(x[5]), x[6] == "1", -1, 0, 0});
        else if (x[0] == "EARLY") early = x[1];
        else { printf("STOP line not understood: %s\n", line.c_str()); return 1; }
    }
    std::ifstream e(fnxm);
    std::stringstream t;
    t << e.rdbuf();
    g.text = t.str();
    g.names = fnxn_carica(g.text.c_str());
    if (!g.names) { printf("STOP %s\n", fnxn_errore_caricamento()); return 1; }
    if (!early.empty()) {
        std::ifstream y(early);
        std::stringstream z;
        z << y.rdbuf();
        if (fnxn_early(g.names, z.str().c_str())) { printf("STOP %s\n", fnxn_errore(g.names)); return 1; }
    }
    int type, w, depth;
    const char *nn;
    for (auto &p : g.in) p.entry = fnxn_trova_in(g.names, p.name.c_str());
    for (auto &p : g.out) p.entry = fnxn_trova_out(g.names, p.name.c_str());
    for (auto &r : g.regs) {
        r.entry = fnxn_trova_esatto(g.names, r.engine.c_str());
        if (r.entry < 0) { printf("STOP register %s not in the .fnxm file\n", r.engine.c_str()); return 1; }
        fnxn_descrivi(g.names, r.entry, &type, &w, &r.words, &depth, &nn);
        r.offset = fnxn_offset(g.names, r.entry);
    }
    for (auto &m : g.mems) {
        m.entry = fnxn_trova_esatto(g.names, m.engine.c_str());
        if (m.entry < 0) { printf("STOP memory %s not in the .fnxm file\n", m.engine.c_str()); return 1; }
        fnxn_descrivi(g.names, m.entry, &type, &w, &m.words, &depth, &nn);
        m.offset = fnxn_offset(g.names, m.entry);
    }
    for (int j = 0; j < 2; j++) g.chip[j].reset(new Chip(so[j], j));
    g.start(true);
    for (size_t k = 0; k < g.regs.size(); k++) {
        int l, r;
        Rig::range(*g.chip[0], g.chip[0]->regs[k], l, r);
        printf("NAME\t%zu\t%d\t%d\n", k, l, r);
    }
    for (size_t k = 0; k < g.mems.size(); k++) {
        int l, r;
        vpiHandle h = g.chip[0]->mems[k][0];
        Rig::range(*g.chip[0], h, l, r);
        Rig::range(*g.chip[0], g.chip[0]->by_index(h, l), l, r);
        printf("WORD\t%zu\t%d\t%d\n", k, l, r);
    }
    std::vector<int> resets;
    for (size_t k = 0; k < g.in.size(); k++) if (g.in[k].reset) resets.push_back((int)k);
    // the resets go to both values, then away from the active one: `way` has the active value of each
    auto active = [&](size_t j, uint64_t way) { int a = g.in[(size_t)resets[j]].active; return a >= 0 ? (uint32_t)a : (uint32_t)(way >> j & 1); };
    auto begin = [&](uint64_t way) {
        std::string d;
        for (int v : {0, 0, 0, 1, 1, 1}) {
            std::map<int, uint32_t> r;
            for (int k : resets) r[k] = (uint32_t)v;
            if (!resets.empty()) g.cycle(r);        // not compared: before any reset the chip can be all X
        }
        for (int k = 0; k < 3; k++) {
            std::map<int, uint32_t> r;
            for (size_t j = 0; j < resets.size(); j++) r[resets[j]] = active(j, way);
            d = g.cycle(r);
        }
        return d;
    };
    auto step = [&](uint64_t way) {
        std::map<int, uint32_t> r;
        for (size_t j = 0; j < resets.size(); j++) r[resets[j]] = active(j, way) ^ (uint32_t)(g.rnd() % 50 != 0);
        return g.cycle(r);
    };
    uint64_t ways = resets.empty() ? 1 : resets.size() < 3 ? 1ull << resets.size() : 8;
    auto way_of = [&](long round) { return resets.size() < 3 ? (uint64_t)round % ways : g.rnd(); };
    for (uint64_t way = 0; way < ways; way++) {
        std::string d = begin(way_of((long)way));
        for (long k = 0; k < plain && d.empty(); k++) d = step(way);
        if (d.empty()) d = g.memories();
        if (!d.empty()) { printf("STOP without any write the chip and the engine differ: %s\n", d.c_str()); return 1; }
    }
    long done = 0, bad = 0, all = 0, words = 0, bad_words = 0;
    for (auto &m : g.mems) all += (long)m.depth * m.words;
    size_t every = all < 20000 ? 1 : 16;        // the memories are compared after so many registers
    for (long round = 0; round < rounds * (long)ways; round++) {
        uint64_t way = way_of(round);
        begin(way);
        for (size_t q = 0; q < g.regs.size(); q++) {
            Reg &r = g.regs[q];
            if (r.bad) continue;
            std::string d;
            Bits x;
            for (int k = 0; k < writes && d.empty(); k++) {
                // the wrapper refuses a write with the active-high reset active: here it waits for its end
                while (r.reset >= 0 && g.last[(size_t)r.reset] && d.empty()) d = step(way);
                if (!d.empty()) break;
                Bits old = g.chip[0]->read(g.chip[0]->regs[q], r.w);
                x = g.random(r.w);
                switch (g.rnd() % 8) {
                case 0: std::fill(x.begin(), x.end(), 0); break;
                case 1: for (auto &y : x) y = ~0u; if (r.w % 32) x.back() &= (1u << (r.w % 32)) - 1; break;
                case 2: case 3: { int b = (int)(g.rnd() % (uint64_t)r.w); x = old; x[(size_t)b / 32] ^= 1u << (b % 32); break; }
                case 4: { uint32_t s = x[0] & 7; std::fill(x.begin(), x.end(), 0); x[0] = r.w < 3 ? s & ((1u << r.w) - 1) : s; break; }
                }
                for (auto &c : g.chip) c->write(c->regs[q], x);
                if (fnxn_scrivi(g.names, g.engine, r.entry, Rig::words(x, r.words).data())) d = fnxn_errore(g.names);
                done++;
                for (int c = 1 + (int)(g.rnd() % 3); c > 0 && d.empty(); c--) d = step(way);
            }
            size_t from = q;            // the registers that can have made the difference
            if (d.empty() && q % every == every - 1) { d = g.memories(); from = q - (every - 1); }
            if (!d.empty()) {
                for (size_t j = from; j <= q; j++) {
                    if (g.regs[j].bad) continue;
                    g.regs[j].bad = true;
                    bad++;
                    printf("BAD\t%zu\twritten with %s, %s\n", j, j == q ? Rig::hex(x).c_str() : "some value", d.c_str());
                }
                g.start(false);
                g.restarts++;
                begin(way);
            }
        }
        // one word at a time of each memory, half of the times one of the first 8, which a chip uses more: the engine refuses some memories (nomi.h, fnxn_no_word)
        for (size_t q = 0; q < g.mems.size(); q++) {
            Mem &m = g.mems[q];
            if (m.bad || fnxn_no_word(g.names, m.entry)) continue;
            std::string d = g.chip[0]->mems[q].size() == 1 ? g.memories() : "", what;      // it finds the words of the memories in the chip
            for (int k = 0; k < 4 * writes && d.empty(); k++) {
                int at = (int)(g.rnd() % (uint64_t)(g.rnd() % 2 ? m.depth : std::min(m.depth, 8)));
                Bits x = g.random(m.w);
                if (g.rnd() % 4 == 0) std::fill(x.begin(), x.end(), 0);
                what = "word " + std::to_string(at) + " written with " + Rig::hex(x);
                for (auto &c : g.chip) c->write(c->mems[q][(size_t)at + 1], x);
                if (fnxn_scrivi_parola(g.names, g.engine, m.entry, m.reversed ? m.depth - 1 - at : at, Rig::words(x, m.words).data())) d = fnxn_errore(g.names);
                words++;
                for (int c = 1 + (int)(g.rnd() % 3); c > 0 && d.empty(); c--) d = step(way);
            }
            if (d.empty()) d = g.memories();
            if (d.empty()) continue;
            m.bad = true;
            bad_words++;
            printf("BADMEM\t%zu\t%s, %s\n", q, what.c_str(), d.c_str());
            g.start(false);
            g.restarts++;
            begin(way);
        }
        std::string d = g.memories();
        if (!d.empty()) { printf("STOP after the writes of a round: %s\n", d.c_str()); return 1; }
    }
    printf("DONE\t%ld writes, %ld cycles, %ld words compared, %ld registers that cannot be written; %ld words of memories written, %ld memories that cannot\n", done, g.cycles, g.compared, bad, words, bad_words);
    fflush(stdout);
    _exit(0);
}
