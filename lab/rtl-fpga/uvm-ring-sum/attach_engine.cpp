// uvm-attach/attach_engine.cpp with four more faults (packet, lap, lapraw, words) and one on the status registers (flip); the rest is the same.
// The program of the engine: runs a compiled chip up to the cycle after which it must stop, reads and writes state by name, and knows nothing of UVM
// or of what the names mean. On the FPGA the host program of the engine takes its place. Messages: link.h.
//   attach_engine --program P.fnxm --native P.so --socket PATH [--threads N] [--wait-ms N]
//     [--shadow S.so]     the same chip in Verilator (shadow.sh), side by side: outputs and registers at every cycle, memories every 1,000 cycles, at every
//                         cycle for the first 3,000 after the first run, and at the end
//     [--flip CYCLE]      with --shadow: changes one bit of the engine, that the comparison must see
//     [--twin FROM:N]     N cycles from FROM also with Macchina::vcycle() from the same state: same registers and copies, outputs, memories, and words between the FPGAs; the registers
//                         that nothing writes still have the value of the start
//     [--break KIND:N]    a fault in the link, at question N (see Fault)      [--break-name END]  the memory or register it acts on
//     [--die N]           ends without a word at question N
// Exit: 0 the run was closed by the other side, 3 a difference, 4 the link broke, 1 anything else.
#include "fase3/modello/motore.cpp"           // at the fixed commit: build.sh gives -I$BASE and checks it
#include "link.h"
#include "shadow.h"
#include <atomic>
#include <cinttypes>
#include <dlfcn.h>
#include <map>
#include <set>
#include <thread>
#include <tuple>
using namespace fnx_link;

static const Macchina *g_machine = nullptr;
extern "C" void native_stop(size_t i, uint32_t address) {
    fprintf(stderr, "ENGINE: %s: address %u\n", g_machine->p.em[i].chi.c_str(), address);
    _exit(1);
}

namespace {
struct Different { std::string text; };
struct Options {
    std::string program, native, socket, shadow, fault, fault_name;
    int threads = 1, wait_ms = 60000;
    long flip = -1, twin_from = -1, twin_n = 0, fault_at = -1, die = -1;
};

struct Engine {
    Macchina m;
    void (*run)(int, uint16_t *, uint8_t *, uint16_t *, int32_t *) = nullptr;
    std::unordered_map<std::string, int> inputs, outputs, registers, memories;
    std::vector<uint32_t> input_now;
    std::vector<std::vector<uint32_t>> out;         // outputs of the last cycle, as they were before the edge
    int threads;
    std::vector<std::thread> crew;
    std::atomic<long> go{0};
    std::atomic<int> task{0}, left{0};
    std::atomic<bool> over{false};

    explicit Engine(const Options &o, Programma &&p) : m(std::move(p)), threads(o.threads) {
        g_machine = &m;
        void *h = dlopen(o.native.c_str(), RTLD_NOW);
        if (!h) throw Errore{dlerror()};
        run = (decltype(run))dlsym(h, "native_run");
        if (!run) throw Errore{"no native_run"};
        auto names = [](auto &list, auto &map) { for (size_t i = 0; i < list.size(); i++) if (!map.emplace(list[i].nome, (int)i).second) throw Errore{list[i].nome + " twice"}; };
        names(m.p.ingressi, inputs); names(m.p.uscite, outputs); names(m.p.registri, registers); names(m.p.memorie, memories);
        input_now.assign(m.p.ingressi.size(), 0);
        out.resize(m.p.uscite.size());
        m.caselle.assign(m.p.scambi.size(), -1);
        for (int t = 1; t < threads; t++) crew.emplace_back([this] {
            for (long seen = 0;;) {
                go.wait(seen);
                seen = go.load();
                if (over.load()) return;
                work();
            }
        });
    }
    ~Engine() {
        over = true; go++; go.notify_all();
        for (auto &t : crew) t.join();
    }
    void work() {
        for (int f; (f = task.fetch_add(1)) < m.p.F;) {
            run(f, m.V.data(), m.C.data(), m.M.data(), m.caselle.data());
            if (left.fetch_sub(1) == 1) left.notify_all();
        }
    }
    void input(int i, uint32_t x) {
        const auto &g = m.p.ingressi[i];
        input_now[i] = x;
        for (size_t j = 0; j < g.parole.size(); j++) for (auto &q : g.parole[j]) m.v(q.core, q.r) = j < 2 ? (uint16_t)(x >> 16 * j) : 0;
    }
    std::vector<uint32_t> words(const std::vector<Posto> &v) const {
        std::vector<uint32_t> r((v.size() + 1) / 2, 0);
        for (size_t j = 0; j < v.size(); j++) r[j / 2] |= (uint32_t)m.V[(size_t)v[j].core * m.p.R + v[j].r] << 16 * (j % 2);
        return r;
    }
    void cycle() {                                  // one cycle; the outputs are read before the exchange, the registers can be read after it
        if (m.k == 0) {                             // the static rules of the ISA
            m.vcycle();
            size_t at = 0;
            for (auto &x : m.p.registri) at += x.parole.size();
            for (size_t i = 0; i < out.size(); i++) {
                const size_t n = m.p.uscite[i].parole.size();
                out[i].assign((n + 1) / 2, 0);
                for (size_t j = 0; j < n; j++) out[i][j / 2] |= (uint32_t)m.foto[at++] << 16 * (j % 2);
            }
            return;
        }
        const bool check = m.k % 100 == 0;
        if (check) std::fill(m.caselle.begin(), m.caselle.end(), -1);
        left = m.p.F; task = 0;
        go++; go.notify_all();
        work();
        for (int l; (l = left.load()) != 0;) left.wait(l);
        for (size_t i = 0; i < out.size(); i++) out[i] = words(m.p.uscite[i].parole);
        if (check) { m.fine(); return; }
        for (size_t i = 0; i < m.p.scambi.size(); i++) for (auto &d : m.p.scambi[i].dest) m.v(d.core, d.r) = (uint16_t)m.caselle[i];
        m.k++;
    }
    uint32_t place_word(const Memoria &x, int place, int k) const {     // 32-bit word k of an element
        const uint16_t *p = &m.M[(size_t)x.core * m.p.W + x.base + (size_t)place * x.ppv];
        return (2 * k < x.ppv ? p[2 * k] : 0) | (2 * k + 1 < x.ppv ? (uint32_t)p[2 * k + 1] << 16 : 0);
    }
    void write(const Memoria &x, int place, uint64_t data) {
        for (int j = 0; j < x.ppv; j++) m.m(x.core, x.base + place * x.ppv + j) = j < 4 ? (uint16_t)(data >> 16 * j) : 0;
    }
};

// The same chip in Verilator, one cycle at a time. Registers that the compiler added to read a memory one cycle early are not in the Verilog.
struct Compare {
    Engine &e;
    Shadow *s;
    struct R { int at; Seen seen; int words; };
    std::vector<R> regs, mems;
    std::vector<Seen> zero;
    std::vector<std::vector<uint32_t>> before;
    long early = 0, words = 0, cycles = 0, memory_words = 0, memory_times = 0, dense_until = 0;
    int stop = -1;
    uint64_t dice = 88172645463325252ull;
    std::vector<uint32_t> stop_after;
    std::atomic<long> go{0}, done{0};               // Verilator works in a thread of its own while the engine does the same cycle
    std::thread beside;
    ~Compare() { go = -1; go.notify_all(); if (beside.joinable()) beside.join(); }

    Compare(Engine &e, const std::string &lib, const std::vector<std::string> &removed) : e(e) {
        void *h = dlopen(lib.c_str(), RTLD_NOW);
        auto make = h ? (Shadow * (*)()) dlsym(h, "shadow_new") : nullptr;
        if (!make) throw Errore{h ? "no shadow_new" : dlerror()};
        s = make();
        for (size_t i = 0; i < e.m.p.registri.size(); i++) {
            auto &r = e.m.p.registri[i];
            if (!r.nome.compare(0, 9, "anticipa/")) { early++; continue; }
            add(regs, (int)i, r.nome, r.w, 0);
        }
        for (size_t i = 0; i < e.m.p.memorie.size(); i++) add(mems, (int)i, e.m.p.memorie[i].nome, e.m.p.memorie[i].w, e.m.p.memorie[i].prof);
        for (auto &n : removed) {
            zero.push_back(s->find(n));
            if (!zero.back().data || e.registers.count(n)) throw Errore{n + ": not a register that only Verilator has"};
        }
        for (auto &r : regs) words += r.words;
        for (auto &x : mems) memory_words += (long)x.words * e.m.p.memorie[x.at].prof;
        auto it = e.outputs.find("stop_next");
        if (it != e.outputs.end()) stop = it->second;
        beside = std::thread([this] {
            for (long seen = 0;;) {
                go.wait(seen);
                if ((seen = go.load()) < 0) return;
                s->settle();
                before.clear();
                for (auto &x : this->e.m.p.uscite) before.push_back(s->get(x.nome));
                s->edge();
                if (stop >= 0) stop_after = s->get("stop");
                done = seen; done.notify_all();
            }
        });
    }
    void add(std::vector<R> &list, int at, const std::string &name, int w, int depth) {
        Seen x = s->find(name);
        if (!x.data || x.bits != w || x.depth != depth) throw Errore{name + ": in Verilator " + (x.data ? std::to_string(x.bits) + " bits, depth " + std::to_string(x.depth) : "missing")};
        list.push_back({at, x, (w + 31) / 32});
    }
    void differ(const std::string &what, uint32_t a, uint32_t b) {
        char t[80];
        snprintf(t, sizeof t, ": engine %08x, Verilator %08x, cycle %ld", a, b, e.m.k);
        throw Different{what + t};
    }
    void inputs() {                                 // before a cycle; the read port of the logic, that UVM does not use, gets random addresses
        for (const char *n : {"hr_agent", "hr_addr"}) if (e.inputs.count(n)) {
            dice ^= dice << 13; dice ^= dice >> 7; dice ^= dice << 17;
            const int i = e.inputs[n];
            e.input(i, (uint32_t)(dice >> 20) & ((1u << e.m.p.ingressi[i].w) - 1));
        }
        for (size_t i = 0; i < e.m.p.ingressi.size(); i++) if (!s->set(e.m.p.ingressi[i].nome, e.input_now[i])) throw Errore{e.m.p.ingressi[i].nome + ": no such input in Verilator"};
        go++; go.notify_all();
    }
    void after() {                                  // after the cycle of the engine
        for (long d; (d = done.load()) != go.load();) done.wait(d);
        for (size_t i = 0; i < before.size(); i++) if ((int)i != stop) {
            if (before[i].size() != e.out[i].size()) throw Errore{e.m.p.uscite[i].nome + ": not an output of Verilator"};
            for (size_t j = 0; j < before[i].size(); j++) if (before[i][j] != e.out[i][j]) differ("output " + e.m.p.uscite[i].nome, e.out[i][j], before[i][j]);
        }
        if (stop >= 0 && stop_after.at(0) != e.out[stop][0]) differ("stop_next", e.out[stop][0], stop_after[0]);
        const uint16_t *V = e.m.V.data();
        for (auto &r : regs) {
            const auto &q = e.m.p.registri[r.at].parole;
            for (int j = 0; j < r.words; j++) {
                uint32_t a = V[(size_t)q[2 * j].core * e.m.p.R + q[2 * j].r];
                if ((size_t)2 * j + 1 < q.size()) a |= (uint32_t)V[(size_t)q[2 * j + 1].core * e.m.p.R + q[2 * j + 1].r] << 16;
                if (a != r.seen.word(0, j)) differ("register " + e.m.p.registri[r.at].nome, a, r.seen.word(0, j));
            }
        }
        for (auto &z : zero) for (int j = 0; 32 * j < z.bits; j++) if (z.word(0, j)) differ("a register the converter took as 0", 0, z.word(0, j));
        cycles++;
        if (cycles <= dense_until || cycles % 1000 == 0) memories();
    }
    void memories() {
        for (auto &x : mems) {
            const Memoria &q = e.m.p.memorie[x.at];
            for (int i = 0; i < q.prof; i++) for (int j = 0; j < x.words; j++) {
                const uint32_t a = e.place_word(q, i, j), b = x.seen.word(i, j);
                if (a != b) differ("memory " + q.nome + "[" + std::to_string(i) + "]", a, b);
            }
        }
        memory_times++;
    }
};

struct Server {
    const Options &o;
    Engine e;
    std::unique_ptr<Compare> c;
    std::unique_ptr<Macchina> twin;
    std::vector<std::tuple<int, int, int>> constants;       // core, register, value
    long twins = 0;
    struct Line { char kind; int at; };             // i input, s status register, r register, m memory
    std::vector<Line> lines;
    std::vector<int> run_inputs, status;
    int stop = -1, pulse = -1;
    std::vector<uint16_t> old_V, old_M, new_V, new_M;   // state at the last two stops, for the fault "early"
    long questions = 0;

    Server(const Options &o, Programma &&p) : o(o), e(o, std::move(p)) {}

    Message hello(const Message &q) {
        std::istringstream in(std::string((const char *)q.words.data(), 4 * q.words.size()).c_str());
        std::string what, name;
        std::vector<std::string> removed;
        Message a;
        while (in >> what >> name) {
            auto look = [&](std::unordered_map<std::string, int> &m) { auto it = m.find(name); return it == m.end() ? -1 : it->second; };
            int i = -1, w = 0, d = 0;
            char k = 0;
            if (what == "removed") { removed.push_back(name); a.words.insert(a.words.end(), {1, 0}); lines.push_back({'-', 0}); continue; }
            if (what == "stop") { i = stop = look(e.outputs); if (i >= 0) w = e.m.p.uscite[i].w; }
            else if (what == "pulse" || what == "input") {
                i = look(e.inputs); if (i >= 0) w = e.m.p.ingressi[i].w;
                if (w > 32) { i = -1; w = 0; }
                k = 'i'; if (what == "pulse") pulse = i; else run_inputs.push_back(i);
            } else if (what == "status" || what == "register") {
                i = look(e.registers); if (i >= 0) w = e.m.p.registri[i].w;
                k = 'r'; if (what == "status") status.push_back(i);
            } else if (what == "memory") { i = look(e.memories); if (i >= 0) { w = e.m.p.memorie[i].w; d = e.m.p.memorie[i].prof; } k = 'm'; }
            else throw Broken{"HELLO: " + what};
            lines.push_back({k, i});
            if (i < 0) fprintf(stderr, "ENGINE: no %s %s\n", what.c_str(), name.c_str());
            a.words.push_back((uint32_t)w); a.words.push_back((uint32_t)d);
        }
        if (!o.shadow.empty()) c = std::make_unique<Compare>(e, o.shadow, removed);
        return a;
    }
    void one_cycle() {
        if (c) c->inputs();
        if (e.m.k == o.twin_from) {
            twin = std::make_unique<Macchina>(Programma(e.m.p));
            twin->k = 1;                            // the first cycle has already been checked
            std::set<std::pair<int, int>> written;  // by an instruction, a word from another FPGA, the host, or named
            for (auto &i : e.m.p.em) if (i.op == SEND) written.insert({i.dest_i, i.rd}); else if (i.op != NOP && i.op != LST && i.op != XSEND) written.insert({i.core, i.rd});
            for (auto &x : e.m.p.scambi) for (auto &q : x.dest) written.insert({q.core, q.r});
            for (auto &x : e.m.p.ingressi) for (auto &g : x.parole) for (auto &q : g) written.insert({q.core, q.r});
            for (auto &x : e.m.p.registri) { for (auto &q : x.parole) written.insert({q.core, q.r}); for (auto &g : x.copie) for (auto &q : g) written.insert({q.core, q.r}); }
            for (int i = 0; i < (int)e.m.p.fc.size(); i++) for (int r = 0; r < e.m.p.R; r++) if (!written.count({i, r})) constants.push_back({i, r, twin->v(i, r)});     // as at the start, 0 too
        }
        if (twin) { twin->V = e.m.V; twin->M = e.m.M; twin->C = e.m.C; }        // from the same state, the same state
        e.cycle();
        if (twin) {
            twin->vcycle();
            for (auto &[core, r, value] : constants) if (e.m.v(core, r) != value) throw Different{"twin: a register that nothing writes, " + std::to_string(r) + " of core " + std::to_string(core)};
            for (auto &x : e.m.p.registri) for (auto &q : x.parole) if (e.m.v(q.core, q.r) != twin->v(q.core, q.r)) throw Different{"twin: register " + x.nome};
            size_t i = 0;
            for (auto &x : e.m.p.registri) i += x.parole.size();
            for (size_t n = 0; n < e.out.size(); n++) for (size_t j = 0; j < e.m.p.uscite[n].parole.size(); j++)
                if ((uint16_t)(e.out[n][j / 2] >> 16 * (j % 2)) != twin->foto[i++]) throw Different{"twin: output " + e.m.p.uscite[n].nome};
            if (e.m.M != twin->M) throw Different{"twin: memory"};
            if (e.m.caselle != twin->caselle) throw Different{"twin: what goes from one FPGA to another"};
            for (auto &x : e.m.p.scambi) for (auto &q : x.dest) if (e.m.v(q.core, q.r) != twin->v(q.core, q.r)) throw Different{"twin: a word arrived from another FPGA"};
            for (auto &x : e.m.p.registri) for (auto &y : x.copie) for (auto &q : y) if (e.m.v(q.core, q.r) != twin->v(q.core, q.r)) throw Different{"twin: a copy of " + x.nome};
            if (++twins == o.twin_n) twin.reset();
        }
        if (c) {
            if (e.m.k == o.flip) {                  // one bit, that the program itself would never notice
                auto &q = e.m.p.registri[c->regs[(size_t)(c->dice % c->regs.size())].at];
                fprintf(stderr, "ENGINE: flipped bit 0 of %s at cycle %ld\n", q.nome.c_str(), e.m.k);
                e.m.v(q.parole[0].core, q.parole[0].r) ^= 1;
            }
            c->after();
        }
    }
    Message run(const Message &q) {
        Run r;
        const size_t head = sizeof r / 4;
        if (q.words.size() < head + run_inputs.size()) throw Broken{"RUN too short"};
        memcpy(&r, q.words.data(), sizeof r);
        if (q.words.size() != head + run_inputs.size() + 4ul * r.writes || (r.stop && stop < 0) || (r.pulse && pulse < 0)) throw Broken{"RUN of the wrong length"};
        for (size_t i = 0; i < run_inputs.size(); i++) e.input(run_inputs[i], q.words[head + i]);
        const uint32_t *w = q.words.data() + head + run_inputs.size();
        for (uint32_t i = 0; i < r.writes; i++, w += 4) {
            if (w[0] >= lines.size() || lines[w[0]].kind != 'm') throw Broken{"RUN: write to what is not a memory"};
            const Memoria &x = e.m.p.memorie[lines[w[0]].at];
            const uint64_t data = w[2] | (uint64_t)w[3] << 32;
            if (w[1] >= (uint32_t)x.prof || (x.w < 64 && data >> x.w)) throw Broken{"RUN: write outside " + x.nome};
            e.write(x, (int)w[1], data);
            if (c) for (auto &y : c->mems) if (y.at == lines[w[0]].at) { y.seen.put((int)w[1], 0, w[2]); y.seen.put((int)w[1], 1, w[3]); }
        }
        if (c && r.stop && !c->dense_until) c->dense_until = c->cycles + 3000;
        bool stopped = false;
        if (pulse >= 0) e.input(pulse, r.pulse);
        for (uint32_t i = 0; i < r.cycles && !stopped; i++) {
            one_cycle();
            if (i == 0 && pulse >= 0) e.input(pulse, 0);
            stopped = r.stop && e.out[stop][0];
        }
        if (o.fault == "early") { old_V.swap(new_V); old_M.swap(new_M); new_V = e.m.V; new_M = e.m.M; }
        Message a;
        a.words.push_back(stopped);
        for (int i : status) { const auto x = e.words(e.m.p.registri[i].parole); a.words.insert(a.words.end(), x.begin(), x.end()); }
        return a;
    }
    Message read(const Message &q) {
        Message a;
        if (q.words.size() % 2) throw Broken{"READ of the wrong length"};
        const bool early = o.fault == "early" && questions >= o.fault_at && !old_V.empty();
        if (early) { e.m.V.swap(old_V); e.m.M.swap(old_M); }
        for (size_t i = 0; i < q.words.size(); i += 2) {
            const uint32_t l = q.words[i], place = q.words[i + 1];
            if (l >= lines.size() || lines[l].at < 0) throw Broken{"READ of a name that is not there"};
            if (lines[l].kind == 'r') { const auto x = e.words(e.m.p.registri[lines[l].at].parole); a.words.insert(a.words.end(), x.begin(), x.end()); }
            else {
                const Memoria &x = e.m.p.memorie[lines[l].at];
                if (lines[l].kind != 'm' || place >= (uint32_t)x.prof) throw Broken{"READ outside a memory"};
                for (int j = 0; 32 * j < x.w; j++) a.words.push_back(e.place_word(x, (int)place, j));
            }
        }
        if (early) { e.m.V.swap(old_V); e.m.M.swap(old_M); }
        return a;
    }

    // ---- faults in the link. lost: no answer; twice: the answer two times; old: the answer before this one; dirty: one bit, after the sum;
    // Before the sum, on a memory or register whose name ends with fault_name: swapped: two places the other way round; double: a place has what the place
    // before it has; shifted: every place has what the next one has; more, fewer: the status register says one more or one less; early: the state of the stop before;
    // packet: a whole record of a core, head and data, of another ring with the same name, with the cycle of the right one; lapraw: a whole record as it was one lap before in the
    // same place; lap: the same with the cycle of the right one; words: two words of data of one record change places; flip: one bit of the status register.
    // crossed: the first new places of two rings with the same name in two cores, one in place of the other.
    bool done = false;
    int struck = 0;
    Message last;
    bool ends(const std::string &s) const { return s.size() >= o.fault_name.size() && !s.compare(s.size() - o.fault_name.size(), std::string::npos, o.fault_name); }
    void before_sum(const Message &q, Message &a) {
        if (done || questions < o.fault_at) return;
        const std::string &f = o.fault;
        if (q.head.kind == RUN && (f == "more" || f == "fewer")) {
            size_t at = 1;
            for (int i : status) {
                const Nome &x = e.m.p.registri[i];
                if (ends(x.nome)) {
                    if (f == "fewer" && a.words[at] == seen_status[i]) break;       // nothing new to lose
                    a.words[at] = (a.words[at] + (f == "more" ? 1 : ~0u)) & ((1u << x.w) - 1); done = true; struck++; return;
                }
                at += (size_t)(x.w + 31) / 32;
            }
        }
        if (q.head.kind == RUN && f == "flip") {
            size_t at = 1;
            for (int i : status) {
                const Nome &x = e.m.p.registri[i];
                if (ends(x.nome)) { const int b = (int)(questions * 7 % x.w); a.words[at + (size_t)b / 32] ^= 1u << b % 32; done = true; struck++; return; }
                at += (size_t)(x.w + 31) / 32;
            }
        }
        if (q.head.kind == READ && (f == "packet" || f == "lap" || f == "lapraw" || f == "words")) whole(q, a);
        if (q.head.kind == READ && (f == "swapped" || f == "double" || f == "shifted" || f == "crossed")) {
            struct Item { uint32_t line, place; size_t at, words; };
            std::vector<Item> v;
            size_t at = 0;
            for (size_t i = 0; i < q.words.size(); i += 2) {
                const Line l = lines[q.words[i]];
                const size_t n = (size_t)((l.kind == 'm' ? e.m.p.memorie[l.at].w : e.m.p.registri[l.at].w) + 31) / 32;
                if (l.kind == 'm' && ends(e.m.p.memorie[l.at].nome) && (v.empty() || (v[0].line == q.words[i]) == (f != "crossed"))) v.push_back({q.words[i], q.words[i + 1], at, n});
                at += n;
            }
            while (v.size() > 1 && std::equal(a.words.begin() + (long)v[0].at, a.words.begin() + (long)(v[0].at + v[0].words), a.words.begin() + (long)v[1].at)) v.erase(v.begin() + 1);
            if (v.size() < 2) return;                   // only equal words: nothing would change, the next stop is tried
            auto copy = [&](size_t to, size_t from) { std::copy_n(a.words.begin() + (long)v[from].at, v[0].words, a.words.begin() + (long)v[to].at); };
            if (f == "swapped" || f == "crossed") std::swap_ranges(a.words.begin() + (long)v[0].at, a.words.begin() + (long)(v[0].at + v[0].words), a.words.begin() + (long)v[1].at);
            if (f == "double") copy(1, 0);
            if (f == "shifted") for (size_t i = 0; i + 1 < v.size(); i++) copy(i, i + 1);
            done = true; struck++;
        }
    }
    std::unordered_map<int, uint32_t> seen_status;
    // A record of a core as UVM asks for it: a place of ...c_head or ...d_head (83 bits) and right after it the 8 words of its data (64 bits each).
    static constexpr size_t RECORD = 3 + 16;
    std::map<std::pair<uint32_t, uint32_t>, std::vector<uint32_t>> lap;     // the last record read in each place, before this answer
    static uint32_t cycle_of(const uint32_t *h) { return h[1] >> 18 | h[2] << 14; }
    static void set_cycle(uint32_t *h, uint32_t c) { h[1] = (h[1] & 0x3ffff) | c << 18; h[2] = (h[2] & ~0x3ffffu) | c >> 14; }
    static bool same(const uint32_t *x, const uint32_t *y) {                // for UVM: words out of the mask are not given to it
        if (!std::equal(x, x + 3, y)) return false;
        for (int j = 0; j < 8; j++) if (x[1] >> (9 + j) & 1 && !std::equal(x + 3 + 2 * j, x + 5 + 2 * j, y + 3 + 2 * j)) return false;
        return true;
    }
    template <class F> void records(const Message &q, Message &a, F f) {
        size_t at = 0;
        for (size_t i = 0; i < q.words.size(); i += 2) {
            const Line l = lines[q.words[i]];
            const std::string *n = l.kind == 'm' ? &e.m.p.memorie[l.at].nome : nullptr;
            if (n && n->size() > 7 && (!n->compare(n->size() - 7, 7, "/c_head") || !n->compare(n->size() - 7, 7, "/d_head"))) f(q.words[i], q.words[i + 1], &a.words[at], ends(*n));
            at += (size_t)((l.kind == 'm' ? e.m.p.memorie[l.at].w : e.m.p.registri[l.at].w) + 31) / 32;
        }
    }
    void whole(const Message &q, Message &a) {                              // if nothing can be changed at this stop, the next one is tried
        struct One { uint32_t line; uint32_t *w; };
        std::vector<One> v;
        const std::string &f = o.fault;
        records(q, a, [&](uint32_t line, uint32_t place, uint32_t *w, bool here) {
            if (done || !here) return;
            std::vector<uint32_t> was(w, w + RECORD), r = was;
            auto it = lap.find({line, place});
            if (f == "words") {
                for (int i = 0; i < 8 && r == was; i++) for (int j = i + 1; j < 8 && r == was; j++)
                    if (w[1] >> (9 + i) & 1 && w[1] >> (9 + j) & 1 && !std::equal(w + 3 + 2 * i, w + 5 + 2 * i, w + 3 + 2 * j)) std::swap_ranges(r.begin() + 3 + 2 * i, r.begin() + 5 + 2 * i, r.begin() + 3 + 2 * j);
            } else if (f == "packet") {
                for (auto &x : v) if (x.line != line && r == was) r.assign(x.w, x.w + RECORD), set_cycle(r.data(), cycle_of(w));
                v.push_back({line, w});
            } else if (it != lap.end()) { r = it->second; if (f == "lap") set_cycle(r.data(), cycle_of(w)); }
            if (!same(r.data(), w)) { std::copy(r.begin(), r.end(), w); done = true; struck++; }
        });
    }

    int serve(Socket &s) {
        Message q;
        const auto t0 = std::chrono::steady_clock::now();
        while (s.take(q)) {
            questions++;
            if (q.head.sum != sum_of(q.head, q.words)) throw Broken{"sum of a question"};
            if (q.head.number != (uint32_t)questions || q.head.cycles != (uint64_t)e.m.k) throw Broken{"question out of order"};
            if (questions == o.die) { fprintf(stderr, "ENGINE: ends here, as asked\n"); _exit(9); }
            Message a;
            switch (q.head.kind) {
            case HELLO: a = hello(q); break;
            case RUN: a = run(q); break;
            case READ: a = read(q); break;
            case BYE: break;
            default: throw Broken{"unknown question"};
            }
            std::vector<std::pair<std::pair<uint32_t, uint32_t>, std::vector<uint32_t>>> fresh;
            if (q.head.kind == READ && !o.fault.compare(0, 3, "lap")) records(q, a, [&](uint32_t line, uint32_t place, uint32_t *w, bool) { fresh.push_back({{line, place}, {w, w + RECORD}}); });
            before_sum(q, a);
            for (auto &x : fresh) lap[x.first] = x.second;
            if (q.head.kind == RUN) { size_t at = 1; for (int i : status) { seen_status[i] = a.words[at]; at += (size_t)(e.m.p.registri[i].w + 31) / 32; } }
            a.head.kind = q.head.kind; a.head.number = q.head.number; a.head.cycles = (uint64_t)e.m.k;
            const bool now = !done && o.fault_at >= 0 && questions >= o.fault_at && q.head.kind != BYE;
            if (o.fault == "early" && q.head.kind == READ && questions >= o.fault_at) struck++;
            if (now && o.fault == "lost") { done = true; struck++; }
            else if (now && o.fault == "old" && last.head.magic) { done = true; struck++; s.give(last, false); }
            else if (now && o.fault == "dirty" && !a.words.empty()) {
                done = true; struck++;
                a.head.magic = MAGIC; a.head.words = (uint32_t)a.words.size(); a.head.sum = sum_of(a.head, a.words);
                a.words[a.words.size() / 2] ^= 4;
                s.give(a, false);
            }
            else {
                last = a;
                s.give(last);
                if (now && o.fault == "twice") { done = true; struck++; s.give(last); }
            }
            if (q.head.kind == BYE) {
                if (c) c->memories();
                const double t = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
                printf("ENGINE cycles %ld questions %ld seconds %.1f threads %d\n", e.m.k, questions, t, o.threads);
                if (c) printf("SAME cycles %ld registers %zu (%ld words) memories %zu (%ld words, %ld times) outputs %zu, not in Verilator %ld, constant 0 %zu\n", c->cycles, c->regs.size(), c->words,
                              c->mems.size(), c->memory_words, c->memory_times, c->before.size() - (c->stop >= 0), c->early, c->zero.size());
                if (twins) printf("TWIN cycles %ld, registers that nothing writes %zu\n", twins, constants.size());
                if (twins != o.twin_n) throw Different{"twin: " + std::to_string(twins) + " cycles of " + std::to_string(o.twin_n)};
                return 0;
            }
        }
        throw Broken{"the other program closed without saying goodbye"};
    }
};
}  // namespace

int main(int argc, char **argv) {
    Options o;
    for (int i = 1; i + 1 < argc; i += 2) {
        const std::string k = argv[i], v = argv[i + 1];
        const size_t c = v.find(':');
        if (k == "--program") o.program = v;
        else if (k == "--native") o.native = v;
        else if (k == "--socket") o.socket = v;
        else if (k == "--threads") o.threads = std::stoi(v);
        else if (k == "--wait-ms") o.wait_ms = std::stoi(v);
        else if (k == "--shadow") o.shadow = v;
        else if (k == "--flip") o.flip = std::stol(v);
        else if (k == "--twin" && c != std::string::npos) { o.twin_from = std::stol(v.substr(0, c)); o.twin_n = std::stol(v.substr(c + 1)); }
        else if (k == "--break" && c != std::string::npos) { o.fault = v.substr(0, c); o.fault_at = std::stol(v.substr(c + 1)); }
        else if (k == "--break-name") o.fault_name = v;
        else if (k == "--die") o.die = std::stol(v);
        else { fprintf(stderr, "unknown option %s\n", k.c_str()); return 2; }
    }
    if (o.program.empty() || o.native.empty() || o.socket.empty() || argc % 2 == 0 || o.threads < 1 || (o.flip >= 0 && o.shadow.empty())) { fprintf(stderr, "usage: see attach_engine.cpp\n"); return 2; }
    setvbuf(stdout, nullptr, _IOLBF, 0);
    std::unique_ptr<Server> server;
    Socket s;
    s.wait_ms = o.wait_ms;
    try {
        std::ifstream in(o.program, std::ios::binary);
        std::stringstream text;
        text << in.rdbuf();
        server = std::make_unique<Server>(o, leggi(text.str()));
        const int l = socket(AF_UNIX, SOCK_STREAM, 0);
        const auto a = address(o.socket);
        unlink(o.socket.c_str());
        if (l < 0 || bind(l, (const sockaddr *)&a, sizeof a) || listen(l, 1)) throw Broken{"cannot listen on " + o.socket};
        pollfd p{l, POLLIN, 0};
        if (poll(&p, 1, o.wait_ms) != 1 || (s.fd = accept(l, nullptr, nullptr)) < 0) throw Broken{"nobody came"};
        unlink(o.socket.c_str());
        struct Say { Server &s; ~Say() { if (!s.o.fault.empty()) printf("FAULT struck %d\n", s.struck); } } say{*server};      // however the run ends
        return server->serve(s);
    } catch (Broken &x) { fprintf(stderr, "ENGINE LINK: %s\n", x.text.c_str()); return 4; }
    catch (Different &x) { fprintf(stderr, "ENGINE DIFFERENT: %s\n", x.text.c_str()); return 3; }
    catch (Errore &x) { fprintf(stderr, "ENGINE: %s\n", x.testo.c_str()); return 1; }
    catch (std::exception &x) { fprintf(stderr, "ENGINE: %s\n", x.what()); return 1; }
}
