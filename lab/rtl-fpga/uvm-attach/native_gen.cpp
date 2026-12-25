// Translates a compiled program (.fnxm) into C++: the same instructions, as a graph of values instead of a schedule, so that the compiler can
// keep short-lived values in registers. The loader is the one of fase3/modello/motore.cpp, included as it is. Usage: native_gen PROGRAM.fnxm OUT_DIR
// What is kept: every rule that depends on the data (address outside the memory; load with a store of the same address in flight).
// What is not: the static rules, which the first cycle of Macchina::controllato() checks in attach_engine.cpp and test_native.cpp; and the final value of
// registers that nobody reads any more (temporaries). Registers, outputs, inputs and copies with a name always have their value.
#include "../fase3/modello/motore.cpp"
#include <algorithm>

namespace {
struct Value { int node, carry; };          // carry: node whose bit 16 is the carry, -1 none, LOADED the carry register at the start of the cycle
constexpr int LOADED = -2;
enum Kind { LOAD = 1000, LOADC, CONST, FINAL, FINALC };
struct Node {
    int op;                                 // Op of motore.cpp or Kind
    long place;                             // LOAD, FINAL: index in V or C; loads and stores: core; XSEND: box; others: constant
    const Emissione *e;
    std::vector<int> args, after;           // values used; nodes that must come before without giving a value
    int piece = -1;
    bool kept = false;                      // used by another piece
};

struct Fpga {
    const Programma &p;
    const int f;
    const std::string dir;
    std::vector<Node> n;
    std::unordered_map<long, Value> now;    // register -> value, when it is no longer the one at the start of the cycle
    std::unordered_map<long, int> loads, carries;
    std::unordered_map<int, int> constants;
    int pieces = 0;
    size_t kept = 0;
    std::unordered_map<int, size_t> slot;

    int add(int op, long place, const Emissione *e, std::vector<int> args) { n.push_back({op, place, e, std::move(args), {}}); return (int)n.size() - 1; }
    int once(std::unordered_map<long, int> &m, int kind, long k) { auto it = m.find(k); return it != m.end() ? it->second : m[k] = add(kind, k, nullptr, {}); }
    int value(long k) { auto it = now.find(k); return it != now.end() ? it->second.node : once(loads, LOAD, k); }
    int carry(long k) {                     // a node that is 0 or 1
        auto it = now.find(k);
        if (it == now.end()) return once(carries, LOADC, k);
        return it->second.carry == -1 ? constant(0) : it->second.carry == LOADED ? once(carries, LOADC, k) : it->second.carry;
    }
    int constant(int v) { auto it = constants.find(v); return it != constants.end() ? it->second : constants[v] = add(CONST, v, nullptr, {}); }

    void graph(const std::vector<uint8_t> &named) {
        const long R = p.R;
        struct Store { const Emissione *e; int node, address; };
        std::unordered_map<int, std::vector<Store>> flying;
        std::unordered_map<int, int> last_store;
        std::unordered_map<int, std::vector<int>> loads_since;
        for (int t = 0; t <= p.vcpl; t++) {
            std::vector<std::pair<long, Value>> late;       // SENDs: the other cores read the old value until the end of the cycle
            std::set<int> cores;
            for (size_t i = p.inizio[t]; i < p.inizio[t + 1]; i++) {
                const Emissione &e = p.em[i];
                if (e.op == NOP || p.fc[e.core].first != f) continue;
                if (!cores.insert(e.core).second) throw Errore{e.chi + ": two instructions of one core in one cycle"};
                const long b = (long)e.core * R;
                auto v = [&](int r) { return value(b + r); };
                int x;
                switch (e.op) {
                case SET: now[b + e.rd] = {constant(e.v), -1}; continue;
                case ADD: case SUB: x = add(e.op, 0, &e, {v(e.a), v(e.b)}); now[b + e.rd] = {x, x}; continue;
                case ADDC: case SUBB: x = add(e.op, 0, &e, {v(e.a), v(e.b), carry(b + e.c)}); now[b + e.rd] = {x, x}; continue;
                case GETC: x = add(e.op, 0, &e, {carry(b + e.a)}); break;
                case MUL: case MULH: case AND_: case OR_: case XOR_: case FSHR: case SEQ: case SLTU: case SLTS: x = add(e.op, 0, &e, {v(e.a), v(e.b)}); break;
                case SHL: case SHR: case SRA: case SLICE: x = add(e.op, 0, &e, {v(e.a)}); break;
                case MUX: x = add(e.op, 0, &e, {v(e.a), v(e.b), v(e.c)}); break;
                case LUT: x = add(e.op, p.tabella[e.core][e.f], &e, {v(e.a), v(e.b), v(e.c), v(e.d)}); break;
                case LLD: {
                    std::vector<int> args{v(e.a)};
                    auto &q = flying[e.core];
                    q.erase(std::remove_if(q.begin(), q.end(), [&](const Store &s) { return s.e->ciclo + p.L <= t; }), q.end());
                    for (auto &s : q) args.push_back(s.address);
                    x = add(e.op, e.core, &e, args);
                    for (auto &s : q) n[x].after.push_back(s.node);
                    if (last_store.count(e.core)) n[x].after.push_back(last_store[e.core]);
                    loads_since[e.core].push_back(x);
                    break;
                }
                case LST: {
                    x = add(e.op, e.core, &e, {v(e.a), v(e.b), v(e.c)});
                    if (last_store.count(e.core)) n[x].after.push_back(last_store[e.core]);
                    for (int y : loads_since[e.core]) n[x].after.push_back(y);
                    loads_since[e.core].clear();
                    last_store[e.core] = x;
                    flying[e.core].push_back({&e, x, n[x].args[0]});
                    continue;
                }
                case SEND: late.push_back({(long)e.dest_i * R + e.rd, {v(e.a), -1}}); continue;
                case XSEND: add(e.op, e.casella_i, &e, {v(e.a)}); continue;
                default: throw Errore{e.chi + ": instruction without meaning"};
                }
                now[b + e.rd] = {x, -1};
            }
            for (auto &x : late) now[x.first] = x.second;
        }
        std::vector<std::pair<long, Value>> end(now.begin(), now.end());
        std::sort(end.begin(), end.end(), [](auto &a, auto &b) { return std::make_pair(a.second.node, a.first) < std::make_pair(b.second.node, b.first); });
        for (auto &x : end) {               // a value stays if it has a name or if the next cycle reads it before writing it
            auto l = loads.find(x.first), c = carries.find(x.first);
            if ((named[x.first] || l != loads.end()) && !(l != loads.end() && l->second == x.second.node)) {
                int y = add(FINAL, x.first, nullptr, {x.second.node});
                if (l != loads.end()) n[y].after.push_back(l->second);
            }
            if (c != carries.end() && x.second.carry != LOADED) {
                int y = add(FINALC, x.first, nullptr, {x.second.carry == -1 ? constant(0) : x.second.carry});
                n[y].after.push_back(c->second);
            }
        }
    }

    std::vector<int> order() {              // depth first from what has an effect: a value is made just before it is used
        std::vector<int> out;
        std::vector<uint8_t> seen(n.size(), 0);
        std::vector<std::pair<int, size_t>> stack;
        for (int s = 0; s < (int)n.size(); s++) {
            const int op = n[s].op;
            if (op != LST && op != XSEND && op != FINAL && op != FINALC && op != LLD) continue;       // LLD: its checks count also if nobody uses the value
            if (!seen[s]) { stack.push_back({s, 0}); seen[s] = 1; }
            while (!stack.empty()) {
                auto &top = stack.back();
                const Node &x = n[top.first];
                const size_t k = top.second++;
                if (k < x.after.size() + x.args.size()) {
                    int y = k < x.after.size() ? x.after[k] : x.args[k - x.after.size()];
                    if (seen[y] == 1) throw Errore{"the values go in a circle"};
                    if (!seen[y]) { seen[y] = 1; stack.push_back({y, 0}); }
                } else { seen[top.first] = 2; out.push_back(top.first); stack.pop_back(); }
            }
        }
        return out;
    }

    std::string use(int y, int piece) {     // a carry is asked with carry_of
        const Node &x = n[y];
        if (x.op == CONST) return std::to_string(x.place) + "u";
        std::string s = x.piece == piece ? "v" + std::to_string(y) : "S[" + std::to_string(slot.at(y)) + "]";
        return s;
    }
    static bool sums(int op) { return op == ADD || op == ADDC || op == SUB || op == SUBB; }
    std::string low(int y, int piece) { return sums(n[y].op) ? "(" + use(y, piece) + "&65535)" : use(y, piece); }
    std::string high(int y, int piece) { return sums(n[y].op) ? "(" + use(y, piece) + ">>16&1)" : use(y, piece); }

    void write() {
        const auto o = order();
        const int SIZE = 1500;
        for (size_t i = 0; i < o.size(); i++) n[o[i]].piece = (int)(i / SIZE);
        pieces = (int)((o.size() + SIZE - 1) / SIZE);
        for (int y : o) for (int a : n[y].args) if (n[a].piece != n[y].piece && n[a].op != CONST && !n[a].kept) { n[a].kept = true; slot[a] = kept++; }
        for (int c = 0; c < pieces; c++) {
            const std::string name = dir + "/f" + std::to_string(f) + "_" + std::to_string(c) + ".cpp";
            FILE *h = fopen(name.c_str(), "w");
            if (!h) throw Errore{"cannot write " + name};
            fprintf(h, "#include \"native.h\"\nextern \"C\" void f%d_%d(uint16_t *__restrict V, uint8_t *__restrict C, uint16_t *__restrict M, int32_t *__restrict X, uint32_t *__restrict S) {\n", f, c);
            for (size_t i = (size_t)c * SIZE; i < std::min(o.size(), (size_t)(c + 1) * SIZE); i++) line(h, o[i], c);
            fputs("}\n", h);
            if (ferror(h) | fclose(h)) throw Errore{name + " not written"};
        }
    }
    void line(FILE *h, int y, int c) {
        const Node &x = n[y];
        auto a = [&](int i) { return low(x.args[i], c); };
        const std::string k = x.e ? std::to_string(x.e->k) : "";
        const long at = x.e ? x.e - p.em.data() : 0;
        std::string r;
        switch (x.op) {
        case CONST: return;
        case LOAD: r = "V[" + std::to_string(x.place) + "]"; break;
        case LOADC: r = "C[" + std::to_string(x.place) + "]"; break;
        case FINAL: fprintf(h, "V[%ld]=%s;\n", x.place, a(0).c_str()); return;
        case FINALC: fprintf(h, "C[%ld]=%s;\n", x.place, high(x.args[0], c).c_str()); return;
        case XSEND: fprintf(h, "X[%ld]=%s;\n", x.place, a(0).c_str()); return;
        case LST: fprintf(h, "{const uint32_t a=%d+%s;if(a>=%d)native_stop(%ld,a);if(%s&1)M[%ldul+a]=%s;}\n", x.e->base, a(0).c_str(), p.W, at, a(2).c_str(), x.place * p.W, a(1).c_str()); return;
        case LLD: {
            fprintf(h, "const uint32_t a%d=%d+%s;if(a%d>=%d)native_stop(%ld,a%d);", y, x.e->base, a(0).c_str(), y, p.W, at, y);
            size_t i = 1;
            for (int s : x.after) if (i < x.args.size()) { fprintf(h, "if(a%d==%d+%s)native_stop(%ld,a%d);", y, n[s].e->base, a((int)i).c_str(), at, y); i++; }
            r = "M[" + std::to_string(x.place * p.W) + "ul+a" + std::to_string(y) + "]";
            break;
        }
        case ADD: r = a(0) + "+" + a(1); break;
        case ADDC: r = a(0) + "+" + a(1) + "+" + high(x.args[2], c); break;
        case SUB: r = a(0) + "-" + a(1); break;
        case SUBB: r = a(0) + "-" + a(1) + "-" + high(x.args[2], c); break;
        case GETC: r = high(x.args[0], c); break;
        case MUL: r = "(" + a(0) + "*" + a(1) + ")&65535"; break;
        case MULH: r = "(" + a(0) + "*" + a(1) + ")>>16"; break;
        case AND_: r = a(0) + "&" + a(1); break;
        case OR_: r = a(0) + "|" + a(1); break;
        case XOR_: r = a(0) + "^" + a(1); break;
        case SHL: r = "(" + a(0) + "<<" + k + ")&65535"; break;
        case SHR: r = a(0) + ">>" + k; break;
        case SRA: r = "(uint32_t)((int16_t)" + a(0) + ">>" + k + ")&65535"; break;
        case FSHR: r = "((" + a(1) + "<<16|" + a(0) + ")>>" + k + ")&65535"; break;
        case SLICE: r = a(0) + ">>" + std::to_string(x.e->lo) + "&" + std::to_string((1u << x.e->w) - 1); break;
        case SEQ: r = a(0) + "==" + a(1); break;
        case SLTU: r = a(0) + "<" + a(1); break;
        case SLTS: r = "(int16_t)" + a(0) + "<(int16_t)" + a(1); break;
        case MUX: r = "(" + a(2) + "&1)?" + a(0) + ":" + a(1); break;
        case LUT: r = "lut<" + std::to_string(x.place) + "u>(" + a(0) + "," + a(1) + "," + a(2) + "," + a(3) + ")"; break;
        default: throw Errore{"unknown value"};
        }
        fprintf(h, "const uint32_t v%d=%s;%s\n", y, r.c_str(), x.kept ? ("S[" + std::to_string(slot.at(y)) + "]=v" + std::to_string(y) + ";").c_str() : "");
    }
};
}  // namespace

int main(int argc, char **argv) {
    if (argc != 3) { fprintf(stderr, "usage: native_gen PROGRAM.fnxm OUT_DIR\n"); return 2; }
    std::ifstream in(argv[1], std::ios::binary);
    std::stringstream text;
    text << in.rdbuf();
    try {
        const Programma p = leggi(text.str());
        std::vector<uint8_t> named(p.fc.size() * p.R, 0);
        auto mark = [&](const std::vector<Posto> &v) { for (auto &q : v) named[(size_t)q.core * p.R + q.r] = 1; };
        for (auto &x : p.registri) { mark(x.parole); for (auto &c : x.copie) mark(c); }
        for (auto &x : p.uscite) mark(x.parole);
        for (auto &x : p.ingressi) for (auto &v : x.parole) mark(v);
        for (auto &x : p.scambi) mark(x.dest);
        FILE *o = fopen((std::string(argv[2]) + "/all.cpp").c_str(), "w");
        if (!o) throw Errore{"cannot write all.cpp"};
        std::string run = "extern \"C\" void native_run(int f, uint16_t *V, uint8_t *C, uint16_t *M, int32_t *X) {\n switch (f) {\n", words = "";
        size_t nodes = 0;
        fputs("#include \"native.h\"\n", o);
        for (int f = 0; f < p.F; f++) {
            Fpga x{p, f, argv[2]};
            x.graph(named);
            x.write();
            nodes += x.n.size();
            words += "static uint32_t S" + std::to_string(f) + "[" + std::to_string(x.kept + 1) + "];\n";
            run += " case " + std::to_string(f) + ":";
            for (int i = 0; i < x.pieces; i++) {
                const std::string g = "f" + std::to_string(f) + "_" + std::to_string(i);
                fprintf(o, "extern \"C\" void %s(uint16_t *, uint8_t *, uint16_t *, int32_t *, uint32_t *);\n", g.c_str());
                run += " " + g + "(V,C,M,X,S" + std::to_string(f) + ");";
            }
            run += " break;\n";
        }
        fputs((words + run + " }\n}\n").c_str(), o);
        if (ferror(o) | fclose(o)) throw Errore{"all.cpp not written"};
        printf("%zu instructions, %zu values\n", p.em.size(), nodes);
    } catch (Errore &e) { fprintf(stderr, "%s\n", e.testo.c_str()); return 1; }
}
