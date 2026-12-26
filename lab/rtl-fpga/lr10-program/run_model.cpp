// Runs a compiled program (.fnxm) in the C++ model of the engine, from reset, with a RISC-V program loaded through the load port,
// and writes every output at every cycle. The model is fase3/modello/motore.cpp, included as it is.
//
// Usage: run_model PROGRAM.fnxm WORDS.hex --cycles N [--trace FILE] [--engine reference|fast] [--threads T] [--full-every K]
//                  [--state FILE] [--save FILE] [--resume FILE] [--after K] [--fault CYCLE:CORE:REGISTER:BIT]
//   Stops K cycles (default 4) after test_done rises, or after N cycles in all (exit code 3: not finished, those K cycles included;
//   1: the model refuses the program or an instruction; 4: a file could not be read or written).
//   --trace   a line with the names, then one line per cycle in hexadecimal; appended to when resuming
//   --engine  reference: Macchina::vcycle() at every cycle.
//             fast: the first cycle with the reference (it checks the static rules of the ISA), then the same instructions in
//             compact form, grouped by kind inside a cycle, FPGAs shared among the threads. FPGAs meet only at the end of a cycle, so the order between them does
//             not matter. Every K cycles (--full-every, default 100) and in the last one, all the checks of Macchina::fine().
//   --state   registers, outputs and memories after the last cycle, 16-bit words in the order of the program document
//   --save / --resume   the whole machine; resuming needs the same program and the same words
//   --fault   flips one bit of one register of one core before that cycle (to see the comparison stop)
// Always prints how many registers and memories changed at least once (fast engine only).
#include "../fase3/modello/motore.cpp"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <memory>
#include <mutex>
#include <set>
#include <thread>

#include "stimulus.h"

namespace {

struct Compact {                    // one instruction, 16 bytes: on lr10 the time goes into reading them from memory
    uint16_t core, dst, a, b, c, d;     // registers of that core
    uint16_t imm;                       // SET: value; LUT: the 16 bits of the function; SLICE: mask; LLD, LST: base; SEND: core of arrival
    uint8_t k, lo;
    uint32_t box() const { return (uint32_t)b << 16 | c; }      // XSEND
};
struct Run { uint8_t op; uint32_t count, cycle; };              // instructions of the same kind in the same cycle
constexpr uint8_t END_CYCLE = 200;  // applies the SENDs of the cycle: until then the other cores read the old value

struct InFlight { uint32_t address, until; };
struct Watched { uint32_t place, owner; uint16_t before; };     // one word of a register of the chip: position in V, register

struct Fast {
    Macchina &m;
    std::vector<std::vector<Compact>> code;                     // per FPGA
    std::vector<std::vector<Run>> runs;                         // per FPGA
    std::vector<std::vector<uint32_t>> source;                  // per FPGA: position in Programma::em, for messages only
    std::vector<std::vector<InFlight>> stores;                  // per core
    std::vector<uint8_t> word_changed;                          // per word of M
    std::vector<std::string> error;
    std::vector<std::vector<Watched>> watched;                  // per FPGA of the master copy
    std::vector<uint8_t> *register_changed = nullptr;
    int threads;
    std::vector<std::thread> pool;
    std::mutex mutex;
    std::condition_variable start, finished;
    long round = 0;
    int running = 0;
    bool closing = false, watching = false;
    std::atomic<int> next{0};

    Fast(Macchina &machine, int n) : m(machine), threads(n) {
        const Programma &p = m.p;
        if (p.fc.size() > 65536 || p.R > 65536 || p.W > 65536) throw Errore{"too large for the fast engine"};
        code.resize(p.F); runs.resize(p.F); source.resize(p.F); error.resize(p.F); watched.resize(p.F);
        stores.resize(p.fc.size()); word_changed.assign(m.M.size(), 0);
        for (int t = 0; t <= p.vcpl; t++) {
            // Two instructions of the same cycle are of different cores (checked below): they touch different registers and
            // different memories, except SENDs, which END_CYCLE applies. So the order inside a cycle is free: by kind.
            std::vector<std::vector<uint32_t>> now(p.F);
            for (size_t i = p.inizio[t]; i < p.inizio[t + 1]; i++) {
                const Emissione &e = p.em[i];
                if (e.op != NOP) now[p.fc[e.core].first].push_back((uint32_t)i);
            }
            for (int f = 0; f < p.F; f++) {
                auto &q = now[f];
                std::stable_sort(q.begin(), q.end(), [&](uint32_t i, uint32_t j) { return p.em[i].op < p.em[j].op; });
                std::set<int> cores;
                bool sends = false;
                for (uint32_t i : q) {
                    const Emissione &e = p.em[i];
                    if (!cores.insert(e.core).second) throw Errore{e.chi + ": two instructions of one core in one cycle"};
                    Compact x{};
                    x.core = (uint16_t)e.core; x.dst = (uint16_t)e.rd; x.a = (uint16_t)e.a; x.b = (uint16_t)e.b; x.c = (uint16_t)e.c;
                    x.d = (uint16_t)e.d; x.k = (uint8_t)e.k; x.lo = (uint8_t)e.lo;
                    if (e.op == SET) x.imm = (uint16_t)e.v;
                    if (e.op == SLICE) x.imm = (uint16_t)((1u << e.w) - 1);
                    if (e.op == LUT) x.imm = p.tabella[e.core][e.f];
                    if (e.op == LLD || e.op == LST) {
                        if (e.base < 0 || e.base >= p.W) throw Errore{e.chi + ": base outside the memory"};
                        x.imm = (uint16_t)e.base;
                    }
                    if (e.op == XSEND) { x.b = (uint16_t)((uint32_t)e.casella_i >> 16); x.c = (uint16_t)e.casella_i; }
                    if (e.op == SEND) { x.imm = (uint16_t)e.dest_i; sends = true; }
                    if (runs[f].empty() || runs[f].back().op != (uint8_t)e.op || runs[f].back().cycle != (uint32_t)t)
                        runs[f].push_back({(uint8_t)e.op, 0, (uint32_t)t});
                    runs[f].back().count++;
                    code[f].push_back(x); source[f].push_back(i);
                }
                if (sends) runs[f].push_back({END_CYCLE, 0, (uint32_t)t});
            }
        }
        for (int i = 1; i < threads; i++) pool.emplace_back([this] { serve(); });
    }
    ~Fast() {
        { std::lock_guard<std::mutex> l(mutex); closing = true; }
        start.notify_all();
        for (auto &t : pool) t.join();
    }
    void take() { for (int f; (f = next.fetch_add(1)) < (int)code.size();) { if (watching) watch(f); else run(f); } }
    void serve() {
        for (long seen = 0;;) {
            { std::unique_lock<std::mutex> l(mutex); start.wait(l, [&] { return closing || round != seen; }); if (closing) return; seen = round; }
            take();
            { std::lock_guard<std::mutex> l(mutex); if (--running == 0) finished.notify_one(); }
        }
    }
    void together(bool watch_) {        // every FPGA once, over all the threads
        { std::lock_guard<std::mutex> l(mutex); watching = watch_; next = 0; running = threads - 1; round++; }
        start.notify_all();
        take();
        { std::unique_lock<std::mutex> l(mutex); finished.wait(l, [&] { return running == 0; }); }
    }
    void cycle() {
        m.caselle.assign(m.p.scambi.size(), -1);
        together(false);
        for (auto &e : error) if (!e.empty()) throw Errore{e};
    }
    void watch(int f) {                 // a register has all its words in one list: no two threads write the same flag
        for (auto &x : watched[f]) if (m.V[x.place] != x.before) { x.before = m.V[x.place]; (*register_changed)[x.owner] = 1; }
    }
    void run(int f) {
        uint16_t *const V0 = m.V.data(), *const M = m.M.data();
        uint8_t *const C0 = m.C.data();
        const uint32_t R = m.p.R, W = m.p.W, L = m.p.L;
        std::vector<std::pair<uint32_t, uint16_t>> pending;
        const Compact *x = code[f].data();
#define EACH(...) for (const Compact *end = x + r.count; x < end; x++) { \
            uint16_t *V = V0 + (size_t)x->core * R; uint8_t *C = C0 + (size_t)x->core * R; (void)V; (void)C; __VA_ARGS__ } break;
#define SIMPLE(value) EACH({ uint16_t y = (uint16_t)(value); V[x->dst] = y; C[x->dst] = 0; })
        for (const Run &r : runs[f]) {
            switch (r.op) {
            case SET: SIMPLE(x->imm)
            case ADD: EACH({ uint32_t s = (uint32_t)V[x->a] + V[x->b]; V[x->dst] = (uint16_t)s; C[x->dst] = (uint8_t)(s >> 16); })
            case ADDC: EACH({ uint32_t s = (uint32_t)V[x->a] + V[x->b] + C[x->c]; V[x->dst] = (uint16_t)s; C[x->dst] = (uint8_t)(s >> 16); })
            case SUB: EACH({ int s = (int)V[x->a] - V[x->b]; V[x->dst] = (uint16_t)s; C[x->dst] = s < 0; })
            case SUBB: EACH({ int s = (int)V[x->a] - V[x->b] - C[x->c]; V[x->dst] = (uint16_t)s; C[x->dst] = s < 0; })
            case GETC: SIMPLE(C[x->a])
            case MUL: SIMPLE((uint32_t)V[x->a] * V[x->b])
            case MULH: SIMPLE(((uint32_t)V[x->a] * V[x->b]) >> 16)
            case AND_: SIMPLE(V[x->a] & V[x->b])
            case OR_: SIMPLE(V[x->a] | V[x->b])
            case XOR_: SIMPLE(V[x->a] ^ V[x->b])
            case SHL: SIMPLE(V[x->a] << x->k)
            case SHR: SIMPLE(V[x->a] >> x->k)
            case SRA: SIMPLE((int16_t)V[x->a] >> x->k)
            case FSHR: SIMPLE((((uint32_t)V[x->b] << 16) | V[x->a]) >> x->k)
            case SLICE: SIMPLE((V[x->a] >> x->lo) & x->imm)
            case SEQ: SIMPLE(V[x->a] == V[x->b])
            case SLTU: SIMPLE(V[x->a] < V[x->b])
            case SLTS: SIMPLE((int16_t)V[x->a] < (int16_t)V[x->b])
            case MUX: SIMPLE((V[x->c] & 1) ? V[x->a] : V[x->b])
            case LUT: SIMPLE(lut(x->imm, V[x->a], V[x->b], V[x->c], V[x->d]))
            case LLD: EACH({
                uint32_t address = (uint32_t)x->imm + V[x->a];
                bool busy = false;
                for (auto &s : stores[x->core]) busy |= s.address == address && r.cycle < s.until;
                if (address >= W || busy) { stop(f, x, address, busy); return; }
                V[x->dst] = M[(size_t)x->core * W + address]; C[x->dst] = 0;
            })
            case LST: EACH({
                uint32_t address = (uint32_t)x->imm + V[x->a];
                if (address >= W) { stop(f, x, address, false); return; }
                auto &q = stores[x->core];
                q.erase(std::remove_if(q.begin(), q.end(), [&](const InFlight &s) { return s.until <= r.cycle; }), q.end());
                q.push_back({address, r.cycle + L});
                if (V[x->c] & 1) {
                    size_t j = (size_t)x->core * W + address;
                    if (M[j] != V[x->b]) { M[j] = V[x->b]; word_changed[j] = 1; }
                }
            })
            case SEND: EACH({ pending.push_back({(uint32_t)x->imm * R + x->dst, V[x->a]}); })
            case XSEND: EACH({ m.caselle[x->box()] = V[x->a]; })
            case END_CYCLE:
                for (auto &s : pending) { V0[s.first] = s.second; C0[s.first] = 0; }
                pending.clear();
                break;
            default: stop(f, x, 0, false); return;
            }
        }
#undef SIMPLE
#undef EACH
        for (uint32_t c = 0; c < stores.size(); c++) if (m.p.fc[c].first == f) stores[c].clear();
    }
    static uint16_t lut(uint16_t t, uint16_t a, uint16_t b, uint16_t c, uint16_t d) {      // bit i of t: value when (d,c,b,a) = i
        auto pair = [&](int i) { return (uint16_t)((a & -(t >> (2 * i + 1) & 1)) | (~a & -(t >> (2 * i) & 1))); };
        uint16_t low = (pair(0) & ~b) | (pair(1) & b), high = (pair(2) & ~b) | (pair(3) & b);
        uint16_t low_d = (pair(4) & ~b) | (pair(5) & b), high_d = (pair(6) & ~b) | (pair(7) & b);
        return (uint16_t)((((low & ~c) | (high & c)) & ~d) | (((low_d & ~c) | (high_d & c)) & d));
    }
    void stop(int f, const Compact *x, uint32_t address, bool busy) {
        error[f] = m.p.em[source[f][x - code[f].data()]].chi + (busy ? ": reads an address with a store in flight: " : ": refused, address ") +
                   std::to_string(address);
    }
    void exchange() {                   // the end of Macchina::fine() without the checks
        for (size_t i = 0; i < m.p.scambi.size(); i++)
            for (auto &d : m.p.scambi[i].dest) { m.v(d.core, d.r) = (uint16_t)m.caselle[i]; m.c(d.core, d.r) = 0; }
        m.k++;
    }
};

uint64_t fingerprint(const std::string &s, uint64_t h = 0xcbf29ce484222325ull) {
    for (unsigned char c : s) h = (h ^ c) * 0x100000001b3ull;
    return h;
}

std::string slurp(const std::string &name) {
    std::ifstream f(name, std::ios::binary);
    if (!f) { fprintf(stderr, "cannot read %s\n", name.c_str()); exit(2); }
    std::stringstream s;
    s << f.rdbuf();
    return s.str();
}

struct Saved { uint64_t program, words; int64_t cycle, done_at, v, m, regs; };

struct Trouble { std::string text; };       // files or arguments, not the program: another exit code

int usage() { fprintf(stderr, "usage: see the top of run_model.cpp\n"); return 2; }

}  // namespace

int main(int argc, char **argv) {
    if (argc < 3) return usage();
    std::map<std::string, std::string> opt = {{"--cycles", ""}, {"--trace", ""}, {"--engine", "fast"}, {"--threads", "4"}, {"--full-every", "100"},
                                              {"--state", ""}, {"--save", ""}, {"--resume", ""}, {"--after", "4"}, {"--fault", ""}};
    for (int i = 3; i < argc; i += 2) {
        if (!opt.count(argv[i]) || i + 1 == argc) return usage();
        opt[argv[i]] = argv[i + 1];
    }
    long limit = atol(opt["--cycles"].c_str()), full_every = atol(opt["--full-every"].c_str()), after = atol(opt["--after"].c_str());
    int threads = atoi(opt["--threads"].c_str());
    bool fast = opt["--engine"] == "fast";
    if (limit < 1 || full_every < 1 || after < 0 || threads < 1 || (!fast && opt["--engine"] != "reference")) return usage();
    long fault_cycle = -1; int fault_core = 0, fault_register = 0, fault_bit = 0;
    if (!opt["--fault"].empty() && sscanf(opt["--fault"].c_str(), "%ld:%d:%d:%d", &fault_cycle, &fault_core, &fault_register, &fault_bit) != 4) return usage();
    auto clock0 = std::chrono::steady_clock::now();
    auto seconds = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - clock0).count(); };
    std::string text = slurp(argv[1]);
    Stimulus stimulus(argv[2]);
    Saved id{fingerprint(text), fingerprint(slurp(argv[2])), 0, -1, 0, 0, 0};
    long cycle = 0, done_at = -1;
    try {
        Macchina m(leggi(text));
        std::string().swap(text);
        const Programma &p = m.p;
        id.v = (int64_t)m.V.size(); id.m = (int64_t)m.M.size(); id.regs = (int64_t)p.registri.size();
        std::unique_ptr<Fast> f(fast ? new Fast(m, threads) : nullptr);
        std::vector<uint8_t> register_changed(p.registri.size(), 0);
        std::vector<Posto> master; std::vector<uint32_t> owner; std::vector<uint16_t> before;
        for (size_t i = 0; i < p.registri.size(); i++) for (auto &q : p.registri[i].parole) { master.push_back(q); owner.push_back((uint32_t)i); }
        std::map<std::string, const Ingresso *> input;
        for (auto &x : p.ingressi) input[x.nome] = &x;
        for (const char *n : {"reset", "load_en", "load_addr", "load_data"}) if (!input.count(n)) throw Trouble{std::string("no input ") + n};
        if (input.size() != 4) throw Trouble{"the program has other inputs"};
        const Nome *done = nullptr;
        for (auto &x : p.uscite) if (x.nome == "test_done") done = &x;
        if (!done) throw Trouble{"no output test_done"};
        if (!opt["--resume"].empty()) {
            std::ifstream s(opt["--resume"], std::ios::binary);
            Saved old{};
            s.read((char *)&old, sizeof old);
            if (!s || old.program != id.program || old.words != id.words || old.v != id.v || old.m != id.m || old.regs != id.regs)
                throw Trouble{"the saved machine belongs to another program"};
            s.read((char *)m.V.data(), 2 * m.V.size()); s.read((char *)m.C.data(), m.C.size()); s.read((char *)m.M.data(), 2 * m.M.size());
            s.read((char *)register_changed.data(), register_changed.size());
            std::vector<uint8_t> words(m.M.size());
            s.read((char *)words.data(), words.size());
            if (!s || s.peek() != EOF) throw Trouble{"the saved machine has the wrong length"};
            if (f) f->word_changed = words;
            cycle = m.k = old.cycle; done_at = old.done_at;
        }
        for (auto &q : master) before.push_back(m.v(q.core, q.r));
        if (f) {
            f->register_changed = &register_changed;
            for (size_t i = 0; i < master.size(); i++) {
                const Posto &home = p.registri[owner[i]].parole[0];             // the FPGA of the first word, for all the words
                f->watched[p.fc[home.core].first].push_back({(uint32_t)((size_t)master[i].core * p.R + master[i].r), owner[i], before[i]});
            }
            for (auto &w : f->watched) std::sort(w.begin(), w.end(), [](const Watched &a, const Watched &b) { return a.place < b.place; });
        }
        FILE *trace = nullptr;
        if (!opt["--trace"].empty()) {
            trace = fopen(opt["--trace"].c_str(), cycle ? "a" : "w");
            if (!trace) throw Trouble{"cannot write the trace"};
            if (!cycle) { fputs("cycle reset", trace); for (auto &x : p.uscite) fprintf(trace, " %s", x.nome.c_str()); fputc('\n', trace); }
        }
        auto put = [&](const char *name, uint64_t value) {
            const Ingresso &x = *input[name];
            for (size_t i = 0; i < x.parole.size(); i++)
                for (auto &q : x.parole[i]) { m.v(q.core, q.r) = (uint16_t)(value >> (16 * i)); m.c(q.core, q.r) = 0; }
        };
        printf("loaded in %.1f s: VCPL %d, %d FPGAs, %zu cores, %zu instructions, %zu registers, %zu memories; %zu words to load; from cycle %ld\n",
               seconds(), p.vcpl, p.F, p.fc.size(), p.em.size(), p.registri.size(), p.memorie.size(), stimulus.words.size(), cycle);
        fflush(stdout);
        double begin = seconds();
        const long first = cycle;
        bool last = false;
        while (!last) {
            last = cycle + 1 >= limit || (done_at >= 0 && cycle >= done_at + after);
            put("reset", stimulus.reset(cycle)); put("load_en", stimulus.load(cycle));
            put("load_addr", stimulus.address(cycle)); put("load_data", stimulus.data(cycle));
            if (cycle == fault_cycle) m.v(fault_core, fault_register) ^= (uint16_t)(1u << fault_bit);
            // outputs are read before the exchange, which can write over them: from `foto` or straight from the registers
            std::string line;
            auto outputs = [&] {
                char number[24];
                snprintf(number, sizeof number, "%ld %d", cycle, (int)stimulus.reset(cycle));
                line = number;
                for (auto &x : p.uscite) {
                    std::string h;
                    for (size_t i = x.parole.size(); i-- > 0;) { snprintf(number, 8, "%04x", m.v(x.parole[i].core, x.parole[i].r)); h += number; }
                    line += ' ' + h.substr(h.size() - (x.w + 3) / 4);
                }
                if (done_at < 0 && (m.v(done->parole[0].core, done->parole[0].r) & 1)) done_at = cycle;
            };
            if (fast && cycle != first) {
                f->cycle();
                outputs();
                if (last || cycle % full_every == 0) m.fine(); else f->exchange();
            } else {                      // Macchina::vcycle(), opened to read the outputs before the exchange
                m.traccia.clear();
                if (cycle == first) {
                    std::vector<uint16_t> old = m.M;
                    m.controllato();
                    if (f) for (size_t i = 0; i < old.size(); i++) if (old[i] != m.M[i]) f->word_changed[i] = 1;
                } else m.veloce();
                outputs();
                m.fine();
            }
            if (f) f->together(true);
            else for (size_t i = 0; i < master.size(); i++) {
                uint16_t x = m.v(master[i].core, master[i].r);
                if (x != before[i]) { before[i] = x; register_changed[owner[i]] = 1; }
            }
            if (trace) { fputs(line.c_str(), trace); fputc('\n', trace); }
            cycle++;
            if (done_at >= 0 && done_at + 1 == cycle) { printf("test_done at cycle %ld (%ld after the reset fell)\n", done_at, done_at - stimulus.reset_cycles); fflush(stdout); }
        }
        if (trace && (ferror(trace) | fclose(trace))) throw Trouble{"the trace was not written"};
        double time = seconds() - begin;
        long changed = std::count(register_changed.begin(), register_changed.end(), 1);
        printf("%ld cycles in %.1f s, %.1f per second; registers changed %ld of %zu", cycle - first, time, (double)(cycle - first) / time, changed, p.registri.size());
        if (f) {
            long memories = 0;
            for (auto &x : p.memorie) {
                bool some = false;                      // a memory can be cut in pieces: `dove` says where each word is
                for (long e = 0; e < x.prof && !some; e++)
                    for (int k = 0; k < x.ppv && !some; k++) some = f->word_changed[x.dove(p.W, e, k)];
                memories += some;
            }
            printf(", memories changed %ld of %zu", memories, p.memorie.size());
        }
        printf("\n");
        if (!opt["--state"].empty()) {
            std::vector<uint16_t> s(m.parole_stato());
            m.stato(s.data());
            std::ofstream out(opt["--state"], std::ios::binary);
            out.write((char *)s.data(), (long)(2 * s.size()));
            if (!out.flush()) throw Trouble{"the state was not written"};
        }
        if (!opt["--save"].empty()) {
            std::ofstream s(opt["--save"], std::ios::binary);
            id.cycle = cycle; id.done_at = done_at;
            std::vector<uint8_t> words = f ? f->word_changed : std::vector<uint8_t>(m.M.size(), 0);
            s.write((char *)&id, sizeof id); s.write((char *)m.V.data(), (long)(2 * m.V.size())); s.write((char *)m.C.data(), (long)m.C.size());
            s.write((char *)m.M.data(), (long)(2 * m.M.size())); s.write((char *)register_changed.data(), (long)register_changed.size());
            s.write((char *)words.data(), (long)words.size());
            if (!s.flush()) throw Trouble{"the machine was not saved"};
        }
    } catch (Trouble &t) {
        printf("TROUBLE at cycle %ld, the run was not made: %s\n", cycle, t.text.c_str());
        return 4;
    } catch (Errore &e) {
        printf("STOPPED at cycle %ld: %s\n", cycle, e.testo.c_str());
        return 1;
    }
    return done_at >= 0 && cycle > done_at + after ? 0 : 3;
}
