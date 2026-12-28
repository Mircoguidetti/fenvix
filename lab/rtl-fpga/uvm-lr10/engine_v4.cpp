// uvm-ring-sum/attach_engine.cpp for the programs of multi-fpga (ISA 4, or 5 with the lane): inside there is the machine of lr10-v4-run/run_v4.cpp instead of the old model.
// Messages, faults and the comparison with Verilator are the same. --twin, the comparison with the old model, is gone: run_v4 has its own proofs against the interpreter.
// The program of the engine: runs a compiled chip up to the cycle after which it must stop, reads and writes state by name, and knows nothing of UVM
// or of what the names mean. On the FPGA the host program of the engine takes its place. Messages: link.h.
//   engine_v4 --program P.run --names P.names --socket PATH [--threads N] [--wait-ms N]        (names.py makes both files; --native is the same as --names, for run.sh of uvm-attach)
//     [--shadow S.so]     the same chip in Verilator (shadow.sh), side by side: outputs and registers at every cycle, memories every 1,000 cycles, at every
//                         cycle for the first 3,000 after the first run, and at the end
//     [--flip CYCLE]      with --shadow: changes one bit of the engine, that the comparison must see
//     [--break KIND:N]    a fault in the link, at question N (see Fault)      [--break-name END]  the memory or register it acts on
//     [--die N]           ends without a word at question N
// Every 100 cycles the copies of every register and the mailboxes have to hold the value of their master. A memory that the program reads one cycle early cannot be written.
// Exit: 0 the run was closed by the other side, 3 a difference, 4 the link broke, 1 anything else.
// everything that run_v4.cpp includes, before it goes in a namespace of its own (it has names like those of link.h)
#include <algorithm>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>
#define LIBRARY
namespace v4 {
#include "run_v4.cpp"                          // at the fixed commit of pinned.sh
}
#include "link.h"
#include "shadow.h"
#include <cinttypes>
#include <dlfcn.h>
#include <sstream>
#include <unordered_map>
using namespace fnx_link;

namespace {
struct Different { std::string text; };
struct Options {
    std::string program, names, socket, shadow, fault, fault_name;
    int threads = 1, wait_ms = 60000;
    long flip = -1, fault_at = -1, die = -1;
};

struct Bad { std::string text; };
struct Name { std::string name; int w; std::vector<uint32_t> at; };            // at: places in V of the 16-bit words of a register
struct Memory { std::string name; int w, depth, words; size_t first; bool early; };     // words: of 16 bits, for one element; early: the program reads it one cycle early

struct Engine {
    v4::Machine m;
    std::vector<uint16_t> &V, &M;
    std::vector<Name> in, outs, regs;
    std::vector<Memory> mems;
    std::unordered_map<std::string, int> inputs, outputs, registers, memories;
    std::vector<uint64_t> input_now;
    std::vector<std::vector<uint32_t>> out;         // outputs of the last cycle, as they were before the edge
    std::vector<int> parts[2];                      // near.py: outputs stop_next_*, busy_next_*; here they become one more output, stop_next
    int joined = -1, draining = -1;
    long k = 0;

    explicit Engine(const Options &o) : m(v4::slurp(o.program), o.threads), V(m.V), M(m.M) {
        std::ifstream f(o.names);
        std::string kind, name;
        size_t word = 0;
        for (int w; f >> kind >> name >> w;) {
            if (kind == "register") {
                Name x{name, w, {}};
                for (int j = 0; 16 * j < w; j++, word++) {
                    if (word >= m.words.size() || m.words[word].owner != regs.size()) throw Bad{name + ": the names are of another program"};
                    x.at.push_back(m.words[word].place);
                }
                regs.push_back(x);
            } else if (kind == "memory") {
                int depth, words, early;
                if (!(f >> depth >> words >> early) || mems.size() >= m.memories.size() || m.memories[mems.size()].n != (size_t)depth * (size_t)words) throw Bad{name + ": the names are of another program"};
                mems.push_back({name, w, depth, words, m.memories[mems.size()].first, early != 0});
            } else throw Bad{"names: " + kind};
        }
        if (!f.eof() || word != m.words.size() || mems.size() != m.memories.size() || (long)regs.size() != m.registers) throw Bad{"the names are of another program"};
        for (size_t i = 0; i < m.input_names.size(); i++) { in.push_back({m.input_names[i], (int)m.input_width[i], {}}); if (m.input_width[i] > 64) throw Bad{"an input of more than 64 bits"}; }
        for (size_t i = 0; i < m.output_names.size(); i++) outs.push_back({m.output_names[i], (int)m.output_width[i], {}});
        for (size_t i = 0; i < outs.size(); i++) for (int j = 0; j < 2; j++) if (!outs[i].name.rfind(j ? "busy_next_" : "stop_next_", 0)) parts[j].push_back((int)i);
        if (!parts[0].empty()) { joined = (int)outs.size(); outs.push_back({"stop_next", 1, {}}); }
        auto names = [](auto &list, auto &map) { for (size_t i = 0; i < list.size(); i++) if (!map.emplace(list[i].name, (int)i).second) throw Bad{list[i].name + " twice"}; };
        names(in, inputs); names(outs, outputs); names(regs, registers); names(mems, memories);
        input_now.assign(in.size(), 0);
        if (joined >= 0) {
            if (parts[0].size() != parts[1].size() + 1 || !outputs.count("stop_next_rest") || !inputs.count("draining")) throw Bad{"stop_next in parts, but not as near.py makes them"};
            draining = inputs["draining"];
        }
        for (auto &x : outs) out.emplace_back((size_t)(x.w + 31) / 32, 0);
    }
    void input(int i, uint64_t x) { input_now[(size_t)i] = x; }
    std::vector<uint32_t> words(const Name &x) const {
        std::vector<uint32_t> r((x.at.size() + 1) / 2, 0);
        for (size_t j = 0; j < x.at.size(); j++) r[j / 2] |= (uint32_t)V[x.at[j]] << 16 * (j % 2);
        return r;
    }
    void cycle() {                                  // Machine::vcycle, but an output may have more than 64 bits
        for (auto &x : m.inputs) m.K[x.at] = (uint16_t)(input_now[(size_t)x.which] >> 16 * x.word);
        m.together(0);
        for (auto &e : m.error) if (!e.empty()) throw v4::Error{e};
        for (auto &x : m.moves) m.K[x.first] = m.X[x.second];
        for (auto &x : out) std::fill(x.begin(), x.end(), 0);
        for (auto &x : m.outputs) out[(size_t)x.which][(size_t)x.word / 2] |= (uint32_t)m.X[x.at] << 16 * (x.word % 2);
        if (joined >= 0) {
            bool any[2] = {false, false};
            for (int j = 0; j < 2; j++) for (int i : parts[j]) any[j] = any[j] || out[(size_t)i][0];
            out[(size_t)joined][0] = any[0] || (input_now[(size_t)draining] && !any[1]);
        }
        if (k++ % 100 == 0) m.check_copies();
    }
    uint32_t place_word(const Memory &x, int place, int k) const {      // 32-bit word k of an element
        const uint16_t *p = &M[x.first + (size_t)place * (size_t)x.words];
        return (2 * k < x.words ? p[2 * k] : 0) | (2 * k + 1 < x.words ? (uint32_t)p[2 * k + 1] << 16 : 0);
    }
    void write(const Memory &x, int place, uint64_t data) {
        if (x.early) throw Bad{x.name + ": the program reads it one cycle early, it cannot be written like this"};
        for (int j = 0; j < x.words; j++) M[x.first + (size_t)place * (size_t)x.words + (size_t)j] = j < 4 ? (uint16_t)(data >> 16 * j) : 0;
    }
    bool part(size_t i) const { return joined >= 0 && (!outs[i].name.rfind("stop_next_", 0) || !outs[i].name.rfind("busy_next_", 0)); }
    void flip(int i) {                              // bit 0 of a register, in all its places
        for (auto &x : m.words) if (x.owner == (uint32_t)i) { m.flip(x.rank, 1); return; }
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
        if (!make) throw Bad{h ? "no shadow_new" : dlerror()};
        s = make();
        for (size_t i = 0; i < e.regs.size(); i++) {
            auto &r = e.regs[i];
            if (!r.name.compare(0, 9, "anticipa/")) { early++; continue; }
            add(regs, (int)i, r.name, r.w, 0);
        }
        for (size_t i = 0; i < e.mems.size(); i++) add(mems, (int)i, e.mems[i].name, e.mems[i].w, e.mems[i].depth);
        for (auto &n : removed) {
            zero.push_back(s->find(n));
            if (!zero.back().data || e.registers.count(n)) throw Bad{n + ": not a register that only Verilator has"};
        }
        for (auto &r : regs) words += r.words;
        for (auto &x : mems) memory_words += (long)x.words * e.mems[x.at].depth;
        auto it = e.outputs.find("stop_next");
        if (it != e.outputs.end()) stop = it->second;
        beside = std::thread([this] {
            for (long seen = 0;;) {
                go.wait(seen);
                if ((seen = go.load()) < 0) return;
                s->settle();
                before.clear();
                for (size_t i = 0; i < this->e.outs.size(); i++) before.push_back(this->e.part(i) ? std::vector<uint32_t>() : s->get(this->e.outs[i].name));
                s->edge();
                if (stop >= 0) stop_after = s->get("stop");
                done = seen; done.notify_all();
            }
        });
    }
    void add(std::vector<R> &list, int at, const std::string &name, int w, int depth) {
        const std::string copy = "u_logic/copy/";    // near.py: u_logic/copy/tN/NAME holds the same words as u_logic/NAME
        Seen x = s->find(name.rfind(copy, 0) ? name : "u_logic/" + name.substr(name.find('/', copy.size()) + 1));
        if (!x.data || x.bits != w || x.depth != depth) throw Bad{name + ": in Verilator " + (x.data ? std::to_string(x.bits) + " bits, depth " + std::to_string(x.depth) : "missing")};
        list.push_back({at, x, (w + 31) / 32});
    }
    void differ(const std::string &what, uint32_t a, uint32_t b) {
        char t[80];
        snprintf(t, sizeof t, ": engine %08x, Verilator %08x, cycle %ld", a, b, e.k);
        throw Different{what + t};
    }
    void inputs() {                                 // before a cycle; the read port of the logic, that UVM does not use, gets random addresses
        for (const char *n : {"hr_agent", "hr_addr"}) if (e.inputs.count(n)) {
            dice ^= dice << 13; dice ^= dice >> 7; dice ^= dice << 17;
            const int i = e.inputs[n];
            e.input(i, (uint32_t)(dice >> 20) & ((1u << e.in[i].w) - 1));
        }
        for (size_t i = 0; i < e.in.size(); i++) if (!s->set(e.in[i].name, e.input_now[i])) throw Bad{e.in[i].name + ": no such input in Verilator"};
        go++; go.notify_all();
    }
    void after() {                                  // after the cycle of the engine
        for (long d; (d = done.load()) != go.load();) done.wait(d);
        for (size_t i = 0; i < before.size(); i++) if ((int)i != stop && !e.part(i)) {         // the parts are checked together, as stop_next
            if (before[i].size() != e.out[i].size()) throw Bad{e.outs[i].name + ": not an output of Verilator"};
            for (size_t j = 0; j < before[i].size(); j++) if (before[i][j] != e.out[i][j]) differ("output " + e.outs[i].name, e.out[i][j], before[i][j]);
        }
        if (stop >= 0 && stop_after.at(0) != e.out[stop][0]) differ("stop_next", e.out[stop][0], stop_after[0]);
        const uint16_t *V = e.V.data();
        for (auto &r : regs) {
            const auto &q = e.regs[r.at].at;
            for (int j = 0; j < r.words; j++) {
                uint32_t a = V[q[2 * j]];
                if ((size_t)2 * j + 1 < q.size()) a |= (uint32_t)V[q[2 * j + 1]] << 16;
                if (a != r.seen.word(0, j)) differ("register " + e.regs[r.at].name, a, r.seen.word(0, j));
            }
        }
        for (auto &z : zero) for (int j = 0; 32 * j < z.bits; j++) if (z.word(0, j)) differ("a register the converter took as 0", 0, z.word(0, j));
        cycles++;
        if (cycles <= dense_until || cycles % 1000 == 0) memories();
    }
    void memories() {
        for (auto &x : mems) {
            const Memory &q = e.mems[x.at];
            for (int i = 0; i < q.depth; i++) for (int j = 0; j < x.words; j++) {
                const uint32_t a = e.place_word(q, i, j), b = x.seen.word(i, j);
                if (a != b) differ("memory " + q.name + "[" + std::to_string(i) + "]", a, b);
            }
        }
        memory_times++;
    }
};

struct Server {
    const Options &o;
    Engine e;
    std::unique_ptr<Compare> c;
    struct Line { char kind; int at; };             // i input, s status register, r register, m memory
    std::vector<Line> lines;
    std::vector<int> run_inputs, status;
    int stop = -1, pulse = -1;
    std::vector<uint16_t> old_V, old_M, new_V, new_M;   // state at the last two stops, for the fault "early"
    long questions = 0;

    explicit Server(const Options &o) : o(o), e(o) {}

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
            if (what == "stop") { i = stop = look(e.outputs); if (i >= 0) w = e.outs[i].w; }
            else if (what == "pulse" || what == "input") {
                i = look(e.inputs); if (i >= 0) w = e.in[i].w;
                if (w > 32) { i = -1; w = 0; }
                k = 'i'; if (what == "pulse") pulse = i; else run_inputs.push_back(i);
            } else if (what == "status" || what == "register") {
                i = look(e.registers); if (i >= 0) w = e.regs[i].w;
                k = 'r'; if (what == "status") status.push_back(i);
            } else if (what == "memory") { i = look(e.memories); if (i >= 0) { w = e.mems[i].w; d = e.mems[i].depth; } k = 'm'; }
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
        e.cycle();
        if (c) {
            if (e.k == o.flip) {                  // one bit, that the program itself would never notice
                const int i = c->regs[(size_t)(c->dice % c->regs.size())].at;
                fprintf(stderr, "ENGINE: flipped bit 0 of %s at cycle %ld\n", e.regs[(size_t)i].name.c_str(), e.k);
                e.flip(i);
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
            const Memory &x = e.mems[lines[w[0]].at];
            const uint64_t data = w[2] | (uint64_t)w[3] << 32;
            if (w[1] >= (uint32_t)x.depth || (x.w < 64 && data >> x.w)) throw Broken{"RUN: write outside " + x.name};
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
        if (o.fault == "early") { old_V.swap(new_V); old_M.swap(new_M); new_V = e.V; new_M = e.M; }
        Message a;
        a.words.push_back(stopped);
        for (int i : status) { const auto x = e.words(e.regs[i]); a.words.insert(a.words.end(), x.begin(), x.end()); }
        return a;
    }
    Message read(const Message &q) {
        Message a;
        if (q.words.size() % 2) throw Broken{"READ of the wrong length"};
        const bool early = o.fault == "early" && questions >= o.fault_at && !old_V.empty();
        if (early) { e.V.swap(old_V); e.M.swap(old_M); }
        for (size_t i = 0; i < q.words.size(); i += 2) {
            const uint32_t l = q.words[i], place = q.words[i + 1];
            if (l >= lines.size() || lines[l].at < 0) throw Broken{"READ of a name that is not there"};
            if (lines[l].kind == 'r') { const auto x = e.words(e.regs[lines[l].at]); a.words.insert(a.words.end(), x.begin(), x.end()); }
            else {
                const Memory &x = e.mems[lines[l].at];
                if (lines[l].kind != 'm' || place >= (uint32_t)x.depth) throw Broken{"READ outside a memory"};
                for (int j = 0; 32 * j < x.w; j++) a.words.push_back(e.place_word(x, (int)place, j));
            }
        }
        if (early) { e.V.swap(old_V); e.M.swap(old_M); }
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
                const Name &x = e.regs[i];
                if (ends(x.name)) {
                    if (f == "fewer" && a.words[at] == seen_status[i]) break;       // nothing new to lose
                    a.words[at] = (a.words[at] + (f == "more" ? 1 : ~0u)) & ((1u << x.w) - 1); done = true; struck++; return;
                }
                at += (size_t)(x.w + 31) / 32;
            }
        }
        if (q.head.kind == RUN && f == "flip") {
            size_t at = 1;
            for (int i : status) {
                const Name &x = e.regs[i];
                if (ends(x.name)) { const int b = (int)(questions * 7 % x.w); a.words[at + (size_t)b / 32] ^= 1u << b % 32; done = true; struck++; return; }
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
                const size_t n = (size_t)((l.kind == 'm' ? e.mems[l.at].w : e.regs[l.at].w) + 31) / 32;
                if (l.kind == 'm' && ends(e.mems[l.at].name) && (v.empty() || (v[0].line == q.words[i]) == (f != "crossed"))) v.push_back({q.words[i], q.words[i + 1], at, n});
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
            const std::string *n = l.kind == 'm' ? &e.mems[l.at].name : nullptr;
            if (n && n->size() > 7 && (!n->compare(n->size() - 7, 7, "/c_head") || !n->compare(n->size() - 7, 7, "/d_head"))) f(q.words[i], q.words[i + 1], &a.words[at], ends(*n));
            at += (size_t)((l.kind == 'm' ? e.mems[l.at].w : e.regs[l.at].w) + 31) / 32;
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
            if (q.head.number != (uint32_t)questions || q.head.cycles != (uint64_t)e.k) throw Broken{"question out of order"};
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
            if (q.head.kind == RUN) { size_t at = 1; for (int i : status) { seen_status[i] = a.words[at]; at += (size_t)(e.regs[i].w + 31) / 32; } }
            a.head.kind = q.head.kind; a.head.number = q.head.number; a.head.cycles = (uint64_t)e.k;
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
                printf("ENGINE cycles %ld questions %ld seconds %.1f threads %d\n", e.k, questions, t, o.threads);
                if (c) printf("SAME cycles %ld registers %zu (%ld words) memories %zu (%ld words, %ld times) outputs %zu, not in Verilator %ld, constant 0 %zu\n", c->cycles, c->regs.size(), c->words,
                              c->mems.size(), c->memory_words, c->memory_times, c->before.size() - (c->stop >= 0), c->early, c->zero.size());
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
        else if (k == "--names" || k == "--native") o.names = v;
        else if (k == "--socket") o.socket = v;
        else if (k == "--threads") o.threads = std::stoi(v);
        else if (k == "--wait-ms") o.wait_ms = std::stoi(v);
        else if (k == "--shadow") o.shadow = v;
        else if (k == "--flip") o.flip = std::stol(v);
        else if (k == "--break" && c != std::string::npos) { o.fault = v.substr(0, c); o.fault_at = std::stol(v.substr(c + 1)); }
        else if (k == "--break-name") o.fault_name = v;
        else if (k == "--die") o.die = std::stol(v);
        else { fprintf(stderr, "unknown option %s\n", k.c_str()); return 2; }
    }
    if (o.program.empty() || o.names.empty() || o.socket.empty() || argc % 2 == 0 || o.threads < 1 || (o.flip >= 0 && o.shadow.empty())) { fprintf(stderr, "usage: see engine_v4.cpp\n"); return 2; }
    setvbuf(stdout, nullptr, _IOLBF, 0);
    std::unique_ptr<Server> server;
    Socket s;
    s.wait_ms = o.wait_ms;
    try {
        server = std::make_unique<Server>(o);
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
    catch (Bad &x) { fprintf(stderr, "ENGINE: %s\n", x.text.c_str()); return 1; }
    catch (v4::Error &x) { fprintf(stderr, "ENGINE: %s\n", x.text.c_str()); return 1; }
    catch (v4::Trouble &x) { fprintf(stderr, "ENGINE: %s\n", x.text.c_str()); return 1; }
    catch (std::exception &x) { fprintf(stderr, "ENGINE: %s\n", x.what()); return 1; }
}
