// The compiled program (.fnxm) against the chip (FNX-IR, chip.h) from one state after another, thousands of them, in one process: every register,
// output and memory word after every cycle. With --faults the same states are given to the program with one instruction changed.
// The engine is the fast one of lr10-program/run_model.cpp, included as it is.
//
// Usage: hard_states PROGRAM.fnxm CHIP.fnx [--states N] [--first I] [--seed S] [--style NAME] [--removed FILE] [--faults FILE] [--drop K]
//                    [--reach] [--check] [--load FILE] [--write FILE]
//   CHIP.fnx   the chip as rewritten by the compiler (NAME.lavoro/chip.fnx), or the one given to it with --removed NAME.tolti.txt
//   --states   states tried, numbered from --first: state i depends only on seed, style and i, so that a job can be cut in pieces
//   --style    how the states are made (states.h)
//   --faults   one per line: LABEL ROW FIELD=VALUE ..., ROW the number of the instruction in the .fnxm (from 0), FIELD op (its name), a, b or f
//   --drop     a fault is not tried any more once K states have seen it (default 1; 0: never)
//   --reach    also counts in how many states the changed instruction gives another value (seen or not)
//   --check    asks the engine about every fault at every state, not only when cone.h sees it: slow, must never disagree
//   --load     instead of making states, read them: lines "state", "reg NAME HEX", "in NAME HEX", "mem NAME INDEX HEX"; what is not named is zero
//   --write    states and what the chip does with them, for check_interpreter.py
// Exit: 0 the program without faults is equal at every state; 1 different, or refused by the model; 4 no comparison was made.
#define main run_model_main
#include "../lr10-program/run_model.cpp"
#undef main
#include "chip.h"
#include "cone.h"
#include "states.h"

struct Fault {
    std::string label;
    size_t row = 0;
    std::vector<std::pair<std::string, int>> change;
    std::unique_ptr<Fast> whole;
    Cone::Change cone;
    Emissione bad;
    long seen = 0, differs = 0, tried = 0, first = -1;
    std::string how;
};

// where every word of the program document lives in the engine and in the chip
struct Link { uint32_t place, limb; uint8_t shift; };
struct Block { size_t engine, chip; uint32_t depth, per, limbs; };

int main(int argc, char **argv) {
    std::map<std::string, std::string> opt = {{"--states", "100"}, {"--first", "0"}, {"--seed", "1"}, {"--style", "uniform"}, {"--removed", ""}, {"--faults", ""},
                                              {"--drop", "1"}, {"--reach", ""}, {"--check", ""}, {"--load", ""}, {"--write", ""}};
    if (argc < 3) { fprintf(stderr, "usage: see the top of hard_states.cpp\n"); return 4; }
    for (int i = 3; i < argc; i++) {
        if (!strcmp(argv[i], "--reach") || !strcmp(argv[i], "--check")) { opt[argv[i]] = "yes"; continue; }
        if (!opt.count(argv[i]) || i + 1 == argc) { fprintf(stderr, "unknown or empty: %s\n", argv[i]); return 4; }
        opt[argv[i]] = argv[i + 1]; i++;
    }
    long state = 0;
    auto clock0 = std::chrono::steady_clock::now();
    auto seconds = [&] { return std::chrono::duration<double>(std::chrono::steady_clock::now() - clock0).count(); };
    try {
        long count = std::stol(opt["--states"]), first = std::stol(opt["--first"]), drop = std::stol(opt["--drop"]);
        Chip chip(argv[2]);
        std::string text = slurp(argv[1]);
        auto print = [](const std::string &s) { uint64_t h = 0xcbf29ce484222325; for (unsigned char x : s) h = (h ^ x) * 0x100000001b3; return h; };      // FNV-1a
        printf("files: program %016llx, chip %016llx, faults %016llx\n", (unsigned long long)print(text), (unsigned long long)print(slurp(argv[2])),
               (unsigned long long)print(opt["--faults"].empty() ? "" : slurp(opt["--faults"])));
        Programma read;
        try { read = leggi(text); } catch (Errore &e) { throw Trouble{"not a whole .fnxm: " + e.testo}; }
        std::string().swap(text);
        Macchina m(std::move(read));
        Programma &p = m.p;
        if (p.fc.size() * (size_t)p.R > UINT32_MAX) throw Trouble{"too large"};

        // the same names on the two sides; what the compiler removed must be in its list
        std::set<std::string> removed;
        if (!opt["--removed"].empty()) { std::istringstream s(slurp(opt["--removed"])); for (std::string x; s >> x;) removed.insert(x); }
        std::map<std::string, uint32_t> reg, input, output;
        std::map<std::string, size_t> mem;
        for (auto &x : chip.registers) reg[x.name] = x.id;
        for (auto &x : chip.inputs) input[x.name] = x.id;
        for (auto &x : chip.outputs) output[x.first] = x.second;
        for (size_t i = 0; i < chip.memories.size(); i++) mem[chip.memories[i].name] = i;
        std::vector<Link> put, compared;         // copies included; only the master, then the outputs
        std::vector<std::string> word_name;
        auto place = [&](const Posto &q) { return (uint32_t)((size_t)q.core * p.R + q.r); };
        auto link = [&](std::map<std::string, uint32_t> &names, const std::string &name, int w, size_t words) {
            auto it = names.find(name);
            if (it == names.end()) throw Trouble{"not in the chip: " + name};
            const Chip::Value &q = chip.value[it->second];
            if ((int)q.w != w || words != (q.w + 15) / 16) throw Trouble{"another width in the chip: " + name};
            return q.at;
        };
        std::set<std::string> known;
        for (auto &x : p.registri) {
            uint32_t at = link(reg, x.nome, x.w, x.parole.size());
            known.insert(x.nome);
            for (size_t j = 0; j < x.parole.size(); j++) {
                Link l{place(x.parole[j]), at + (uint32_t)j / 4, (uint8_t)(16 * (j % 4))};
                compared.push_back(l); put.push_back(l); word_name.push_back(x.nome);
                for (auto &c : x.copie) { l.place = place(c[j]); if (l.place != compared.back().place) put.push_back(l); }
            }
        }
        for (size_t i = 0, j = 0; i < put.size(); i++) {      // before any state: what the registers, copies too, hold when the machine is switched on
            while (compared[j].limb != put[i].limb || compared[j].shift != put[i].shift) j++;
            if (m.V[put[i].place] != (uint16_t)(chip.v[put[i].limb] >> put[i].shift)) { printf("DIFFERENT without faults: another value at the start in %s\n", word_name[j].c_str()); return 1; }
        }
        for (auto &x : reg) if (!known.count(x.first) && !removed.count(x.first)) throw Trouble{"register of the chip neither in the program nor removed: " + x.first};
        for (auto &x : p.ingressi) {
            uint32_t at = link(input, x.nome, x.w, x.parole.size());
            for (size_t j = 0; j < x.parole.size(); j++) for (auto &q : x.parole[j]) put.push_back({place(q), at + (uint32_t)j / 4, (uint8_t)(16 * (j % 4))});
        }
        if (p.uscite.size() != chip.outputs.size()) throw Trouble{"another number of outputs"};
        std::set<std::string> shown;
        for (auto &x : p.uscite) {
            if (!shown.insert(x.nome).second) throw Trouble{"the same output twice: " + x.nome};
            uint32_t at = link(output, x.nome, x.w, x.parole.size());
            for (size_t j = 0; j < x.parole.size(); j++) { compared.push_back({0, at + (uint32_t)j / 4, (uint8_t)(16 * (j % 4))}); word_name.push_back(x.nome); }
        }
        const size_t register_words = compared.size() - [&] { size_t n = 0; for (auto &x : p.uscite) n += x.parole.size(); return n; }();
        std::vector<Block> blocks;
        for (auto &x : p.memorie) {
            auto it = mem.find(x.nome);
            if (it == mem.end()) throw Trouble{"memory not in the chip: " + x.nome};
            const Chip::Memory &d = chip.memories[it->second];
            if ((int)d.w != x.w || (int)d.depth != x.prof || x.ppv != (x.w + 15) / 16) throw Trouble{"another size in the chip: " + x.nome};
            if (x.divisa) throw Trouble{"a memory in many cores, not handled here: " + x.nome};
            blocks.push_back({x.dove(p.W, 0, 0), d.at, (uint32_t)x.prof, (uint32_t)x.ppv, d.words});
            known.insert(x.nome);
        }
        for (auto &x : mem) if (!known.count(x.first) && !removed.count(x.first)) throw Trouble{"memory of the chip neither in the program nor removed: " + x.first};

        std::vector<Fault> faults;
        std::unique_ptr<Cone> cone;
        if (!opt["--faults"].empty()) cone.reset(new Cone(p));
        if (!opt["--faults"].empty()) {
            std::istringstream s(slurp(opt["--faults"]));
            for (std::string l; std::getline(s, l);) {
                std::istringstream x(l);
                Fault f;
                if (!(x >> f.label >> f.row) || f.row >= p.em.size()) throw Trouble{"fault not understood: " + l};
                for (std::string c; x >> c;) { size_t e = c.find('='); if (e == std::string::npos) throw Trouble{"fault not understood: " + l}; 
                    std::string field = c.substr(0, e), to = c.substr(e + 1);
                    f.change.push_back({field, field == "op" ? (int)(std::find(NOMI, NOMI + NUM_OP, to) - NOMI) : std::stoi(to)}); }
                Emissione &e = p.em[f.row], good = e;
                for (auto &c : f.change) {
                    if (c.first == "op") { if (c.second < 0 || c.second >= NUM_OP) throw Trouble{"no such operation: " + l}; e.op = c.second; }
                    else if (c.first == "a") e.a = c.second;
                    else if (c.first == "b") e.b = c.second;
                    else if (c.first == "f") { if (c.second < 0 || c.second > 31) throw Trouble{"no such table: " + l}; e.f = c.second; }
                    else throw Trouble{"fault not understood: " + l};
                }
                if (e.op == good.op && e.a == good.a && e.b == good.b && e.f == good.f) throw Trouble{"the fault changes nothing: " + l};
                f.bad = e;
                e = good;
                f.cone = cone->change(f.row, f.bad);
                faults.push_back(std::move(f));
            }
            if (faults.empty()) throw Trouble{"no fault in the list"};
        }
        Fast good(m, 1);
        std::unique_ptr<Loaded> loaded;
        if (!opt["--load"].empty()) { loaded.reset(new Loaded(chip, opt["--load"])); first = 0; count = (long)loaded->size(); }
        std::unique_ptr<States> made;
        if (!loaded) made.reset(new States(chip, opt["--style"], std::stoull(opt["--seed"])));
        std::unique_ptr<std::ofstream> out;
        if (!opt["--write"].empty()) out.reset(new std::ofstream(opt["--write"], std::ios::binary));
        auto dump_outputs = [&] { if (out) for (auto &x : chip.outputs) out->write((char *)&chip.v[chip.value[x.second].at], 8 * chip.value[x.second].words()); };
        auto dump = [&] {
            if (!out) return;
            for (auto &x : chip.inputs) out->write((char *)&chip.v[chip.value[x.id].at], 8 * chip.value[x.id].words());
            for (auto &x : chip.registers) out->write((char *)&chip.v[chip.value[x.id].at], 8 * chip.value[x.id].words());
            out->write((char *)chip.m.data(), (long)(8 * chip.m.size()));
        };
        printf("loaded in %.1f s: %zu operations, %zu registers, %zu memories in the chip; %zu instructions, VCPL %d; %zu faults\n", seconds(), chip.nodes.size(),
               chip.registers.size(), chip.memories.size(), p.em.size(), p.vcpl, faults.size());
        fflush(stdout);
        if (count < 1) throw Trouble{"no states"};
        if (made && made->program && first) throw Trouble{"a run starts from state 0"};

        // One run is compared in two ways. The short one, most of the time: registers and outputs before the exchange, every box written, copies after
        // it, memories. It is equal only if Macchina::fine() and Macchina::stato() would find the same. Those two, as they are, are used at the first
        // state, at one in FULL and to confirm every fault the first time it is seen, from a machine written again from nothing.
        const long FULL = 50;
        std::vector<Link> master(compared.begin(), compared.begin() + (long)register_words);
        for (auto &x : p.uscite) for (auto &q : x.parole) { Link l = compared[master.size()]; l.place = place(q); master.push_back(l); }
        std::vector<uint32_t> copies, copied;    // place of a copy, position of its value in right
        { size_t i = 0; for (auto &x : p.registri) { for (auto &c : x.copie) for (size_t j = 0; j < c.size(); j++) { copies.push_back(place(c[j])); copied.push_back((uint32_t)(i + j)); } i += x.parole.size(); } }
        size_t memory_words = 0;
        for (auto &b : blocks) memory_words += (size_t)b.depth * b.per;
        if (master.size() + memory_words != m.parole_stato()) throw Trouble{"the state of the model has another size"};
        std::vector<uint16_t> V, before(memory_words), right(m.parole_stato()), found(m.parole_stato());
        std::vector<uint8_t> C, moved(chip.registers.size(), 0), moved_memory(chip.memories.size(), 0);
        std::vector<uint64_t> before_v, before_m;
        auto pack = [&](uint16_t *to) {          // the memories of the chip as 16-bit words, in the order of the program document
            for (auto &b : blocks) {
                const uint64_t *from = &chip.m[b.chip];
                for (uint32_t i = 0; i < b.depth; i++, from += b.limbs) for (uint32_t j = 0; j < b.per; j++) *to++ = (uint16_t)(from[j / 4] >> 16 * (j % 4));
            }
        };
        auto reset_memory = [&](bool all) {
            if (all) std::fill(m.M.begin(), m.M.end(), 0);
            const uint16_t *from = before.data();
            for (auto &b : blocks) { size_t n = (size_t)b.depth * b.per; memcpy(&m.M[b.engine], from, 2 * n); from += n; }
        };
        auto reset = [&](bool all) { memcpy(m.V.data(), V.data(), 2 * V.size()); memcpy(m.C.data(), C.data(), C.size()); reset_memory(all); };
        auto clear = [&](Fast &f) { for (auto &s : f.stores) s.clear(); for (auto &s : f.error) s.clear(); };
        // one run of the engine from this state, the long way: empty when it ends like the chip
        auto run = [&](Fast *f) -> std::string {
            try {
                if (f) f->cycle(); else m.controllato();       // the first state checks the static rules, as run_model does
                m.fine();
            } catch (Errore &e) {
                if (f) clear(*f);
                return "refused by the model: " + e.testo.substr(0, 160);
            }
            m.stato(found.data());
            if (found == right) return "";
            size_t w = (size_t)(std::mismatch(found.begin(), found.end(), right.begin()).first - found.begin()), n = 0;
            for (size_t j = 0; j < found.size(); j++) n += found[j] != right[j];
            std::string name;
            if (w < word_name.size()) name = word_name[w];
            else { size_t i = word_name.size(); for (size_t b = 0; b < blocks.size(); b++) { size_t k = (size_t)blocks[b].depth * blocks[b].per; if (w < i + k) { name = p.memorie[b].nome; break; } i += k; } }
            return std::to_string(n) + " words, first in " + name;
        };
        auto equal = [&](Fast &f) {              // the short way
            try { f.cycle(); } catch (Errore &) { clear(f); return false; }
            for (size_t i = 0; i < master.size(); i++) if (m.V[master[i].place] != right[i]) return false;
            for (int32_t x : m.caselle) if (x < 0) return false;
            f.exchange();
            for (size_t i = 0; i < copies.size(); i++) if (m.V[copies[i]] != right[copied[i]]) return false;
            const uint16_t *want = right.data() + master.size();
            for (auto &b : blocks) { size_t n = (size_t)b.depth * b.per; if (memcmp(&m.M[b.engine], want, 2 * n)) return false; want += n; }
            return true;
        };
        long only_here = 0;
        std::vector<uint16_t> memory0(cone ? m.M.size() : 0, 0);      // the memories before the cycle, laid out as in the engine
        auto start_memory = [&] {
            const uint16_t *from = before.data();
            for (auto &b : blocks) { size_t n = (size_t)b.depth * b.per; memcpy(&memory0[b.engine], from, 2 * n); from += n; }
            return memory0.data();
        };
        double begin = seconds();
        for (state = first; state < first + count; state++) {
            if (loaded) loaded->set(chip, (size_t)state); else made->set(chip, state);
            const bool full = (state - first) % FULL == 0;
            for (auto &l : put) { m.V[l.place] = (uint16_t)(chip.v[l.limb] >> l.shift); m.C[l.place] = 0; }
            pack(before.data());
            reset_memory(full);
            V = m.V; C = m.C;
            dump();
            before_v = chip.v; before_m = chip.m;
            chip.evaluate();
            for (size_t i = register_words; i < compared.size(); i++) right[i] = (uint16_t)(chip.v[compared[i].limb] >> compared[i].shift);      // outputs: of this cycle
            dump_outputs();
            chip.edge();                         // registers and memories: after it
            dump();
            for (size_t i = 0; i < register_words; i++) right[i] = (uint16_t)(chip.v[compared[i].limb] >> compared[i].shift);
            pack(right.data() + compared.size());
            for (size_t i = 0; i < chip.registers.size(); i++) if (!moved[i]) {
                const Chip::Value &q = chip.value[chip.registers[i].id];
                moved[i] = memcmp(&chip.v[q.at], &before_v[q.at], 8 * q.words()) != 0;
            }
            for (size_t i = 0; i < chip.memories.size(); i++) if (!moved_memory[i]) {
                const Chip::Memory &d = chip.memories[i];
                moved_memory[i] = memcmp(&chip.m[d.at], &before_m[d.at], 8 * (size_t)d.depth * d.words) != 0;
            }
            std::string said = full ? run(state == first ? nullptr : &good) : "";
            if (!full && !equal(good)) { reset(true); said = run(&good); if (said.empty()) said = "only in the short comparison"; }
            if (!said.empty()) {
                printf("DIFFERENT without faults: state %ld, %s\n", state, said.c_str());
                return 1;
            }
            if (cone) cone->good(V.data(), C.data(), start_memory());
            for (auto &f : faults) {
                if (drop && f.seen >= drop) continue;
                f.tried++;
                bool differs, seen = cone->fault(f.cone, differs);
                f.differs += differs;
                if (!seen && opt["--check"].empty()) continue;
                Emissione &e = p.em[f.row];
                if (!f.whole) { std::swap(e, f.bad); f.whole.reset(new Fast(m, 1)); std::swap(e, f.bad); }
                reset(false);
                if (equal(*f.whole)) { only_here += seen; continue; }
                if (!seen) throw Trouble{f.label + ": the engine sees it and cone.h does not"};
                if (!f.seen++) {
                    reset(true);
                    f.first = state; f.how = run(f.whole.get());
                    if (f.how.empty()) throw Trouble{f.label + ": seen only in the short comparison"};
                    reset(true);
                }
                if (drop && f.seen >= drop) f.whole.reset();
            }
        }
        long a = std::count(moved.begin(), moved.end(), 1), b = std::count(moved_memory.begin(), moved_memory.end(), 1);
        printf("EQUAL: %ld states from %ld, %s, %zu words at each; change %ld of %zu registers and %ld of %zu memories; %.1f states per second\n", count, first,
               loaded ? "read from a file" : ("style " + opt["--style"] + ", seed " + opt["--seed"]).c_str(), right.size(), a, moved.size(), b, moved_memory.size(),
               (double)count / (seconds() - begin));
        long all = 0;
        for (auto &f : faults) {
            all += f.seen > 0;
            printf("%s %s", f.label.c_str(), f.seen ? "SEEN" : "NOT SEEN");
            if (f.seen) printf(" by %ld of %ld states, first %ld: %s", f.seen, f.tried, f.first, f.how.c_str()); else printf(" in %ld states", f.tried);
            if (!opt["--reach"].empty()) printf("; the instruction gives another value in %ld", f.differs);
            printf("\n");
        }
        if (!faults.empty()) printf("%ld of %zu faults seen; %ld times cone.h alone saw one, not counted%s\n", all, faults.size(), only_here,
                                    opt["--check"].empty() ? "" : "; the engine asked at every state");
        if (out && !out->flush()) throw Trouble{"the states were not written"};
        return 0;
    } catch (Trouble &t) { printf("TROUBLE at state %ld, no comparison: %s\n", state, t.text.c_str());
    } catch (ChipError &t) { printf("TROUBLE at state %ld, no comparison: chip: %s\n", state, t.text.c_str());
    } catch (Errore &t) { printf("TROUBLE at state %ld, no comparison: %s\n", state, t.testo.c_str());
    } catch (std::exception &t) { printf("TROUBLE at state %ld, no comparison: %s\n", state, t.what()); }
    return 4;
}
