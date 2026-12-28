// G2 (PIANO-v4 fase 5): ricerca per nome in C++, sopra il modello del motore usato da fuori (fase2/modello/motore.cpp,
// non cambiato). Legge le sezioni dei nomi del file `.fnxm` (IN, REG, OUT, MEM, SCAMBI; formato di
// fase2/modello/esporta.py, saltando il resto con gli stessi conteggi che legge motore.cpp) e dà, per ogni nome, i posti
// (core, registro) delle sue parole da 16 bit. Con questi posti legge e scrive lo stato da fuori, con le funzioni C del
// motore (fnxm_leggi_v, fnxm_scrivi_v, fnxm_scrivi_c, fnxm_stato).
//
// Regole (le stesse del motore e di veloce.py):
// - un ingresso si scrive in tutti i posti di ogni sua parola, con C = 0 (veloce.Macchina.scrivi_ingressi);
// - un registro si legge dal padrone; si scrive nel padrone e in tutte le copie, con C = 0 (a fine Vcycle il motore
//   controlla che ogni copia sia uguale al padrone);
// - un'uscita si legge solo dalla fotografia di fine Vcycle (fnxm_stato), perché una sua parola può stare su un posto
//   di arrivo dello scambio (motore.cpp, fine(): "un'uscita può stare su un registro di arrivo dello scambio"); lo
//   stesso vale per un registro con il padrone su un posto di arrivo dello scambio (controllato al caricamento);
// - una memoria si legge dalla fotografia (fnxm_stato); **non si scrive**: il motore non ha una funzione C che scriva
//   le memorie (motore.cpp, extern "C": solo fnxm_scrivi_v e fnxm_scrivi_c, che scrivono i registri dei core).
//   Serve una funzione in più nel motore (dipendenza scritta in RISULTATI.md).
//   It is there now (fnxm_scrivi_m), but this function stays closed: the proofs of other works count on it. One word of a memory is
//   written by fnxn_scrivi_parola, which also does again the reads that the compiler does one cycle before (early_reads.py).
// - un programma con il contenuto iniziale delle memorie (versione 101) e letture anticipate: **neanche i registri si
//   scrivono**. Un registro di una lettura anticipata tiene la parola letta il ciclo prima: cambiando il registro da cui
//   viene il suo indirizzo resterebbe quella vecchia, e qui non c'è come rifarla.
// Tre elenchi di nomi separati, come nel FNX-IR (fnx.py: ingressi, uscite, stato): ingressi (fnxn_trova_in), uscite
// (fnxn_trova_out) e stato, cioè registri e memorie (fnxn_trova). Così un ingresso, un'uscita e un registro possono
// avere lo stesso nome, qualunque sia il nome (revisioni gstack dei giri 1 e 2, B1).
// Nello stato un nome si cerca così com'è; se non c'è, con i `.` cambiati in `/` (nel FNX-IR i percorsi sono con `/`,
// nei banchi SystemVerilog con `.`). Se le due forme danno due nomi diversi, la ricerca si ferma (nome ambiguo).
// fnxn_trova_esatto cerca nello stato senza cambiare i `.` (il guscio generato, che ha i nomi esatti del FNX-IR).
#include "nomi.h"

#include <cstdint>
#include <cstdio>
#include <cstring>
#include <map>
#include <set>
#include <sstream>
#include <string>
#include <vector>

extern "C" {
int fnxm_leggi_v(void *m, int core, int r);
void fnxm_scrivi_v(void *m, int core, int r, int x);
void fnxm_scrivi_c(void *m, int core, int r, int x);
long fnxm_parole_stato(void *m);
void fnxm_stato(void *m, uint16_t *out);
int fnxm_scrivi_m(void *m, int i, long entry, const uint16_t *words);
const char *fnxm_errore(void *m);
}

namespace {

// ---------- a value of any width and the operations of the FNX-IR (fase1/fnxir/ops.py), for the addresses of the early reads
struct Bits {
    int w = 0;
    std::vector<uint32_t> x;            // word 0 = bits 0..31; the bits above w are 0
    explicit Bits(int width = 0) : w(width), x((size_t)(width + 31) / 32) {}
    bool at(long i) const { return i < w && x[(size_t)i / 32] >> (i % 32) & 1; }
    void put(long i) { x[(size_t)i / 32] |= 1u << (i % 32); }
    Bits &cut() { if (w % 32) x.back() &= (1u << (w % 32)) - 1; return *this; }
    bool zero() const { for (uint32_t y : x) if (y) return false; return true; }
    bool negative() const { return w && at(w - 1); }
    // the value if it is less than limit, or limit
    long below(long limit) const {
        for (size_t k = 2; k < x.size(); k++) if (x[k]) return limit;
        uint64_t v = (x.empty() ? 0 : x[0]) | (x.size() > 1 ? (uint64_t)x[1] << 32 : 0);
        return v < (uint64_t)limit ? (long)v : limit;
    }
};
int compare(const Bits &a, const Bits &b) {      // the same width
    for (size_t k = a.x.size(); k-- > 0;) if (a.x[k] != b.x[k]) return a.x[k] < b.x[k] ? -1 : 1;
    return 0;
}
Bits plus(const Bits &a, const Bits &b, bool minus) {
    Bits r(a.w);
    uint64_t c = minus;
    for (size_t k = 0; k < r.x.size(); k++) { c += (uint64_t)a.x[k] + (minus ? ~b.x[k] : b.x[k]); r.x[k] = (uint32_t)c; c >>= 32; }
    return r.cut();
}
Bits piece(const Bits &a, long from, int w) {    // bits from .. from + w - 1, 0 above the width
    Bits r(w);
    for (int i = 0; i < w; i++) if (a.at(from + i)) r.put(i);
    return r;
}
void divide(const Bits &a, const Bits &b, Bits &q, Bits &r) {
    q = Bits(a.w); r = Bits(a.w + 1);
    Bits d = piece(b, 0, a.w + 1);
    for (int i = a.w; i-- > 0;) {
        for (size_t k = r.x.size(); k-- > 0;) r.x[k] = r.x[k] << 1 | (k ? r.x[k - 1] >> 31 : (uint32_t)a.at(i));
        r.cut();
        if (compare(r, d) >= 0) { r = plus(r, d, true); q.put(i); }
    }
    r = piece(r, 0, a.w);
}
Bits operation(const std::string &op, int w, const std::vector<const Bits *> &a, long number) {
    Bits r(w);
    auto bit = [&](bool x) { if (x) r.put(0); return r; };
    if (op == "and" || op == "or" || op == "xor") {
        for (size_t k = 0; k < r.x.size(); k++)
            r.x[k] = op == "and" ? a[0]->x[k] & a[1]->x[k] : op == "or" ? a[0]->x[k] | a[1]->x[k] : a[0]->x[k] ^ a[1]->x[k];
        return r;
    }
    if (op == "add" || op == "sub") return plus(*a[0], *a[1], op == "sub");
    if (op == "mul") {
        for (size_t i = 0; i < r.x.size(); i++) {
            uint64_t c = 0;
            for (size_t j = 0; i + j < r.x.size(); j++) { c += (uint64_t)a[0]->x[i] * a[1]->x[j] + r.x[i + j]; r.x[i + j] = (uint32_t)c; c >>= 32; }
        }
        return r.cut();
    }
    if (op == "divu" || op == "modu" || op == "divs" || op == "mods") {     // by zero: 0, as Verilator
        if (a[1]->zero()) return r;
        bool sign = op.back() == 's', rest = op[0] == 'm', na = sign && a[0]->negative(), nb = sign && a[1]->negative();
        Bits none(w), x = na ? plus(none, *a[0], true) : *a[0], y = nb ? plus(none, *a[1], true) : *a[1], q, m;
        // the least number by -1 at 32 and 64 bits: 0, as Verilator (ops.py)
        if ((w == 32 || w == 64) && na && nb && compare(x, *a[0]) == 0 && y.below(2) == 1) return r;
        divide(x, y, q, m);
        return rest ? (na ? plus(none, m, true) : m) : (na != nb ? plus(none, q, true) : q);
    }
    if (op == "shl" || op == "shru" || op == "shrs") {
        long n = a[1]->below(w);
        bool fill = op == "shrs" && a[0]->negative();
        for (int i = 0; i < w; i++) if (op == "shl" ? i >= n && a[0]->at(i - n) : i + n < w ? a[0]->at(i + n) : fill) r.put(i);
        return r;
    }
    if (op == "eq") return bit(compare(*a[0], *a[1]) == 0);
    if (op == "ne") return bit(compare(*a[0], *a[1]) != 0);
    if (op.size() == 3 && (op[0] == 'u' || op[0] == 's') && (op[1] == 'l' || op[1] == 'g')) {   // ult ule ugt uge slt sle sgt sge
        int c = op[0] == 's' && a[0]->negative() != a[1]->negative() ? (a[0]->negative() ? -1 : 1) : compare(*a[0], *a[1]);
        return bit((op[2] == 'e' && c == 0) || (op[1] == 'l' ? c < 0 : c > 0));
    }
    if (op == "mux") return a[0]->at(0) ? *a[1] : *a[2];
    if (op == "extract") return piece(*a[0], number, w);
    if (op == "concat" || op == "repl") {        // the first argument has the high bits
        long to = 0;
        for (size_t k = op == "repl" ? (size_t)(w / a[0]->w) : a.size(); k-- > 0;) {
            const Bits &y = op == "repl" ? *a[0] : *a[k];
            for (int i = 0; i < y.w; i++) if (y.at(i)) r.put(to + i);
            to += y.w;
        }
        return r;
    }
    throw std::string("operation " + op + " not known");
}

// a read that the compiler does one cycle before: its register has always the word of `memory` at the address that `nodes` give now
struct Argument { char kind; int k; };          // r: the register of entry k; e: the early read k; n: the node k
struct Node { std::string op; int w; std::vector<Argument> args; long number = 0; Bits constant; };
struct Early { int reg, memory; std::vector<Node> nodes; Argument address; };

struct Posto { int core, r; };

struct Voce {
    std::string nome;
    int tipo = 0;                                  // FNXN_IN, FNXN_REG, FNXN_OUT, FNXN_MEM
    int w = 0, np = 0;                             // larghezza, parole da 16 bit (per voce, nelle memorie)
    std::vector<std::vector<Posto>> ingresso;      // ingressi: per parola, i posti
    std::vector<Posto> padrone;                    // registri e uscite: un posto per parola
    std::vector<std::vector<Posto>> copie;         // registri
    long offset = 0;                               // posizione nella fotografia (fnxm_stato)
    bool da_foto = false;                          // si legge dalla fotografia
    bool image = false;                            // a memory filled from a file
    int memory = -1;                               // memories: the place in MEM
    int prof = 0;                                  // memorie: profondità
};

struct Errore { std::string testo; };

struct Lettore {
    std::istringstream in;
    explicit Lettore(const std::string &s) : in(s) {}
    long n() {
        long x;
        if (!(in >> x)) throw Errore{"file .fnxm malformato: numero atteso"};
        return x;
    }
    std::string s() {
        std::string x;
        if (!(in >> x)) throw Errore{"file .fnxm malformato: testo atteso"};
        return x;
    }
    void parola(const char *atteso) {
        std::string x = s();
        if (x != atteso) throw Errore{std::string("file .fnxm malformato: atteso ") + atteso + ", trovato " + x};
    }
};

std::string da_hex(const std::string &h) {        // come motore.cpp: '-' = testo vuoto
    if (h == "-") return "";
    if (h.size() % 2) throw Errore{"file .fnxm: nome in esadecimale di lunghezza dispari"};
    std::string s;
    for (size_t i = 0; i < h.size(); i += 2) {
        char *fine = nullptr;
        std::string due = h.substr(i, 2);
        long c = strtol(due.c_str(), &fine, 16);
        if (*fine) throw Errore{"file .fnxm: nome non esadecimale"};
        s.push_back((char)c);
    }
    return s;
}

struct Nomi {
    std::vector<Voce> voci;
    std::map<std::string, int> indice[3];          // 0 = stato (registri e memorie), 1 = ingressi, 2 = uscite
    static int elenco(int tipo) { return tipo == FNXN_IN ? 1 : tipo == FNXN_OUT ? 2 : 0; }
    long parole_stato = 0;
    long anticipate = 0;                           // letture anticipate di un programma con immagini
    std::vector<int> early_registers;              // the registers of the early reads, by their name (anticipa.PREFISSO)
    std::vector<Early> early;                      // how to do them again (fnxn_early)
    int R = 0, ncore = 0;
    std::string errore;
    std::vector<uint16_t> foto;                    // buffer per fnxm_stato

    Posto posto(Lettore &r) {
        Posto p{(int)r.n(), (int)r.n()};
        if (p.core < 0 || p.core >= ncore || p.r < 0 || p.r >= R) throw Errore{"file .fnxm: posto fuori dai limiti"};
        return p;
    }
    void aggiungi(Voce v) {
        auto &ix = indice[elenco(v.tipo)];
        if (ix.count(v.nome)) throw Errore{"nome ripetuto nel file .fnxm: " + v.nome};
        ix[v.nome] = (int)voci.size();
        voci.push_back(std::move(v));
    }

    explicit Nomi(const std::string &testo) {
        Lettore r(testo);
        r.parola("FNXM");
        long versione = r.n();
        if (versione != 1 && versione != 101) throw Errore{"file .fnxm: versione diversa da 1 e 101"};
        r.parola("P");
        long P[8];
        for (auto &x : P) x = r.n();               // F NX NY R W P L vcpl
        R = (int)P[3];
        r.parola("OPS");
        long nops = r.n();
        for (long i = 0; i < nops; i++) r.s();
        r.parola("CORE");
        ncore = (int)r.n();
        for (int i = 0; i < ncore; i++) {
            r.n(); r.n();                          // fpga, core
            for (int t = 0; t < 32; t++) r.n();    // tabella
            long ni = r.n();
            for (long j = 0; j < 2 * ni; j++) r.n();
        }
        r.parola("E");
        long ne = r.n();
        for (long i = 0; i < ne; i++) {            // ciclo core op + 13 campi + testo
            for (int j = 0; j < 16; j++) r.n();
            r.s();
        }
        r.parola("IN");
        long nin = r.n();
        for (long i = 0; i < nin; i++) {
            Voce v; v.tipo = FNXN_IN; v.nome = da_hex(r.s()); v.w = (int)r.n(); v.np = (int)r.n();
            if (v.np < 1 || v.w <= 16 * (v.np - 1) || v.w > 16 * v.np) throw Errore{"larghezza di un ingresso"};
            for (int j = 0; j < v.np; j++) {
                long m = r.n();
                std::vector<Posto> ps;
                for (long q = 0; q < m; q++) ps.push_back(posto(r));
                v.ingresso.push_back(ps);
            }
            aggiungi(v);
        }
        for (int tipo : {FNXN_REG, FNXN_OUT}) {
            r.parola(tipo == FNXN_REG ? "REG" : "OUT");
            long n = r.n();
            for (long i = 0; i < n; i++) {
                Voce v; v.tipo = tipo; v.nome = da_hex(r.s()); v.w = (int)r.n(); v.np = (int)r.n();
                long ncopie = r.n();
                if (v.np < 1 || v.w <= 16 * (v.np - 1) || v.w > 16 * v.np || ncopie < 0)
                    throw Errore{"larghezza di un nome"};
                for (int j = 0; j < v.np; j++) v.padrone.push_back(posto(r));
                for (long q = 0; q < ncopie; q++) {
                    std::vector<Posto> c;
                    for (int j = 0; j < v.np; j++) c.push_back(posto(r));
                    v.copie.push_back(c);
                }
                v.offset = parole_stato;
                parole_stato += v.np;
                v.da_foto = tipo == FNXN_OUT;
                aggiungi(v);
            }
        }
        r.parola("MEM");
        long nm = r.n();
        for (long i = 0; i < nm; i++) {
            Voce v; v.tipo = FNXN_MEM; v.nome = da_hex(r.s());
            long core = r.n(); v.w = (int)r.n(); v.prof = (int)r.n(); v.np = (int)r.n(); r.n();   // base; se è divisa il banco
            if (core == -1) {                      // divisa fra più core: nella fotografia è una memoria come le altre, i pezzi li conosce il motore
                long pezzi = r.n();
                if (pezzi < 2) throw Errore{"memoria divisa in meno di due pezzi"};
                for (long j = 0; j < pezzi; j++) { core = r.n(); r.n(); if (core < 0 || core >= ncore) break; }
            }
            if (core < 0 || core >= ncore || v.np < 1 || v.prof < 1 || v.w <= 16 * (v.np - 1) || v.w > 16 * v.np)
                throw Errore{"memoria fuori dai limiti"};
            v.offset = parole_stato;
            v.memory = (int)i;
            parole_stato += (long)v.prof * v.np;
            v.da_foto = true;
            aggiungi(v);
        }
        r.parola("SCAMBI");
        long ns = r.n();
        std::set<std::pair<int, int>> arrivi;
        for (long i = 0; i < ns; i++) {
            r.n(); r.n();
            long nd = r.n();
            for (long j = 0; j < nd; j++) { Posto p = posto(r); arrivi.insert({p.core, p.r}); }
        }
        if (versione == 101) {                     // il contenuto lo carica il motore: qui si salta con gli stessi conteggi
            r.parola("IMAGES");
            long ni = r.n();
            if (ni < 1) throw Errore{"file .fnxm: versione 101 senza immagini"};
            for (long i = 0; i < ni; i++) {
                long m = r.n(), nv = r.n();
                if (m < 0 || m >= nm) throw Errore{"file .fnxm: immagine di una memoria che non c'è"};
                voci[voci.size() - (size_t)(nm - m)].image = true;
                for (long j = 0; j < nv * (1 + voci[voci.size() - (size_t)(nm - m)].np); j++) r.n();
            }
            r.parola("LOADABLE");
            long nl = r.n();
            for (long i = 0; i < nl; i++) r.n();
            r.parola("DERIVED");
            anticipate = r.n();
        }
        r.parola("FINE");
        for (auto &v : voci)
            if (v.tipo == FNXN_REG)
                for (auto &p : v.padrone)
                    if (arrivi.count({p.core, p.r})) v.da_foto = true;
        foto.resize((size_t)parole_stato);
        for (size_t i = 0; i < voci.size(); i++)
            if (voci[i].tipo == FNXN_REG && voci[i].nome.compare(0, 9, "anticipa/") == 0) early_registers.push_back((int)i);
    }

    // the text of early_reads.py: for each read, in an order where one that is in the address of another comes first, `register memory nodes`
    // (names in hexadecimal), then a line for each node `operation width arguments (kind number)... [number, or a constant in hexadecimal]`,
    // then the address
    void read_early(const std::string &text) {
        Lettore r(text);
        r.parola("EARLY");
        long n = r.n();
        early.clear();
        auto entry = [&](const std::string &hex, int type) {
            auto a = indice[0].find(da_hex(hex));
            if (a == indice[0].end() || voci[(size_t)a->second].tipo != type) throw Errore{"early reads: a name that is not in the program"};
            return a->second;
        };
        for (long i = 0; i < n; i++) {
            Early e;
            e.reg = entry(r.s(), FNXN_REG);
            e.memory = entry(r.s(), FNXN_MEM);
            if (voci[(size_t)e.reg].w != voci[(size_t)e.memory].w) throw Errore{"early reads: another width"};
            auto argument = [&]() {
                std::string kind = r.s();
                Argument a{kind[0], kind == "r" ? entry(r.s(), FNXN_REG) : (int)r.n()};
                if (kind != "r" && (a.k < 0 || a.k >= (long)(kind == "e" ? early.size() : kind == "n" ? e.nodes.size() : 0))) throw Errore{"early reads: argument"};
                return a;
            };
            long nodes = r.n();
            for (long j = 0; j < nodes; j++) {
                Node x;
                x.op = r.s(); x.w = (int)r.n();
                if (x.w < 1) throw Errore{"early reads: width"};
                for (long k = r.n(); k > 0; k--) x.args.push_back(argument());
                if (x.op == "extract") x.number = r.n();
                if (x.op == "const") {
                    std::string hex = r.s();
                    x.constant = Bits(x.w);
                    for (size_t k = 0; k < hex.size(); k++) {
                        int digit = (int)strtol(std::string(1, hex[hex.size() - 1 - k]).c_str(), nullptr, 16);
                        for (int b = 0; b < 4; b++) if (digit >> b & 1 && (long)(4 * k + b) < x.w) x.constant.put((long)(4 * k + b));
                    }
                }
                e.nodes.push_back(x);
            }
            e.address = argument();
            early.push_back(e);
        }
        r.parola("END");
    }

    // the registers of the early reads as they must be now, from the registers and from the memories of `foto`
    std::vector<Bits> early_values(void *m) {
        std::vector<Bits> got;
        for (auto &e : early) {
            std::vector<Bits> nodes;
            auto value = [&](const Argument &a) {
                if (a.kind == 'e') return got[(size_t)a.k];
                if (a.kind == 'n') return nodes[(size_t)a.k];
                return now(m, a.k);
            };
            for (auto &x : e.nodes) {
                std::vector<Bits> values;
                for (auto &a : x.args) values.push_back(value(a));
                std::vector<const Bits *> args;
                for (auto &y : values) args.push_back(&y);
                nodes.push_back(x.op == "const" ? x.constant : operation(x.op, x.w, args, x.number));
            }
            const Voce &v = voci[(size_t)e.memory];
            long at = value(e.address).below(v.prof);
            Bits word(v.w);             // 0 out of the memory
            for (int j = 0; j < v.np && at < v.prof; j++) word.x[(size_t)j / 2] |= (uint32_t)foto[(size_t)(v.offset + at * v.np + j)] << (16 * (j % 2));
            got.push_back(word);
        }
        return got;
    }
    Bits now(void *m, int i) {                     // a register in its place, not in the picture of the last Vcycle
        const Voce &v = voci[(size_t)i];
        Bits x(v.w);
        for (int j = 0; j < v.np; j++) x.x[(size_t)j / 2] |= (uint32_t)(uint16_t)fnxm_leggi_v(m, v.padrone[(size_t)j].core, v.padrone[(size_t)j].r) << (16 * (j % 2));
        return x;
    }

    int trova_in(int quale, const std::string &nome) {
        auto a = indice[quale].find(nome);
        if (a != indice[quale].end()) return a->second;
        errore = std::string(quale == 1 ? "ingresso" : quale == 2 ? "uscita" : "nome") + " sconosciuto: " + nome;
        return -1;
    }
    int trova(const std::string &nome) {
        auto &ix = indice[0];
        auto a = ix.find(nome);
        std::string con_barre = nome;
        for (auto &c : con_barre) if (c == '.') c = '/';
        auto b = ix.find(con_barre);
        if (a != ix.end() && b != ix.end() && a->second != b->second) {
            errore = "nome ambiguo: " + nome + " e " + con_barre + " sono due nomi diversi";
            return -1;
        }
        if (a != ix.end()) return a->second;
        if (b != ix.end()) return b->second;
        errore = "nome sconosciuto: " + nome;
        return -1;
    }

    bool larghezza_ok(const Voce &v, const uint16_t *parole) {
        int resto = v.w - 16 * (v.np - 1);         // bit validi nell'ultima parola, 1..16
        return resto == 16 || (parole[v.np - 1] >> resto) == 0;
    }
};

thread_local std::string errore_caricamento;

}  // namespace

extern "C" {

void *fnxn_carica(const char *testo) {
    try {
        return new Nomi(testo);
    } catch (Errore &e) {
        errore_caricamento = e.testo;
    } catch (std::exception &e) {
        errore_caricamento = std::string("file .fnxm malformato: ") + e.what();
    }
    return nullptr;
}
const char *fnxn_errore_caricamento() { return errore_caricamento.c_str(); }
void fnxn_libera(void *n) { delete (Nomi *)n; }
const char *fnxn_errore(void *n) { return ((Nomi *)n)->errore.c_str(); }
int fnxn_quanti(void *n) { return (int)((Nomi *)n)->voci.size(); }

int fnxn_trova(void *nn, const char *nome) { return ((Nomi *)nn)->trova(nome); }
int fnxn_trova_esatto(void *nn, const char *nome) { return ((Nomi *)nn)->trova_in(0, nome); }
int fnxn_trova_in(void *nn, const char *nome) { return ((Nomi *)nn)->trova_in(1, nome); }
int fnxn_trova_out(void *nn, const char *nome) { return ((Nomi *)nn)->trova_in(2, nome); }

// descrizione della voce i: tipo, larghezza, parole da 16 bit (per voce nelle memorie), profondità (memorie, altrimenti
// 1) e nome; -1 se i è fuori lista
int fnxn_descrivi(void *nn, int i, int *tipo, int *w, int *np, int *prof, const char **nome) {
    Nomi *n = (Nomi *)nn;
    if (i < 0 || i >= (int)n->voci.size()) { n->errore = "voce fuori lista"; return -1; }
    const Voce &v = n->voci[i];
    *tipo = v.tipo; *w = v.w; *np = v.np; *prof = v.tipo == FNXN_MEM ? v.prof : 1;
    *nome = v.nome.c_str();
    return 0;
}

// true se la voce i si legge dalla fotografia di fine Vcycle (uscite, memorie, registri con il padrone su un posto di
// arrivo dello scambio): fra due Vcycle una scrittura non si vede in lettura fino al Vcycle dopo
int fnxn_da_foto(void *nn, int i) {
    Nomi *n = (Nomi *)nn;
    return i >= 0 && i < (int)n->voci.size() && n->voci[i].da_foto;
}

// where entry i starts in the picture of the state (fnxm_stato); -1 for an input or an entry that is not there
long fnxn_offset(void *nn, int i) {
    Nomi *n = (Nomi *)nn;
    return i >= 0 && i < (int)n->voci.size() && n->voci[i].tipo != FNXN_IN ? n->voci[i].offset : -1;
}

// legge la voce i (per una memoria, la voce `voce`) in parole[0 .. np-1], parola 0 = bit 0..15; 0 = fatto
int fnxn_leggi(void *nn, void *m, int i, long voce, uint16_t *parole) {
    Nomi *n = (Nomi *)nn;
    if (i < 0 || i >= (int)n->voci.size()) { n->errore = "voce fuori lista"; return 1; }
    const Voce &v = n->voci[i];
    if (v.tipo == FNXN_IN) { n->errore = v.nome + ": è un ingresso, si scrive e non si legge"; return 1; }
    if (v.tipo == FNXN_MEM && (voce < 0 || voce >= v.prof)) {
        n->errore = v.nome + ": voce " + std::to_string(voce) + " fuori dalla profondità " + std::to_string(v.prof);
        return 1;
    }
    if (!v.da_foto) {
        for (int j = 0; j < v.np; j++) parole[j] = (uint16_t)fnxm_leggi_v(m, v.padrone[j].core, v.padrone[j].r);
        return 0;
    }
    if (fnxm_parole_stato(m) != n->parole_stato) {
        n->errore = "il file .fnxm dei nomi non è quello caricato nel motore (parole dello stato diverse)";
        return 1;
    }
    fnxm_stato(m, n->foto.data());
    long da = v.offset + (v.tipo == FNXN_MEM ? voce * v.np : 0);
    memcpy(parole, n->foto.data() + da, sizeof(uint16_t) * v.np);
    return 0;
}

// scrive la voce i (ingresso o registro) da parole[0 .. np-1]; 0 = fatto. Si ferma se un bit è acceso sopra la
// larghezza, per un'uscita (non è stato: la calcola il Vcycle) e per una memoria (vedi sopra)
int fnxn_scrivi(void *nn, void *m, int i, const uint16_t *parole) {
    Nomi *n = (Nomi *)nn;
    if (i < 0 || i >= (int)n->voci.size()) { n->errore = "voce fuori lista"; return 1; }
    const Voce &v = n->voci[i];
    if (v.tipo == FNXN_OUT) { n->errore = v.nome + ": è un'uscita, la calcola il Vcycle"; return 1; }
    if (v.tipo == FNXN_MEM) {
        n->errore = v.nome + ": il motore non ha una funzione C per scrivere le memorie (serve fnxm_scrivi_m)";
        return 1;
    }
    if (!n->larghezza_ok(v, parole)) {
        n->errore = v.nome + ": bit accesi sopra la larghezza " + std::to_string(v.w);
        return 1;
    }
    if (v.tipo == FNXN_IN) {
        for (int j = 0; j < v.np; j++)
            for (auto &p : v.ingresso[j]) { fnxm_scrivi_v(m, p.core, p.r, parole[j]); fnxm_scrivi_c(m, p.core, p.r, 0); }
        return 0;
    }
    if (n->anticipate) {
        n->errore = v.nome + ": il programma ha il contenuto iniziale di una memoria (immagine) e letture anticipate: un registro non si scrive da fuori";
        return 1;
    }
    for (int j = 0; j < v.np; j++) {
        fnxm_scrivi_v(m, v.padrone[j].core, v.padrone[j].r, parole[j]);
        fnxm_scrivi_c(m, v.padrone[j].core, v.padrone[j].r, 0);
#ifndef NOMI_ROTTO   // versione rotta apposta per prova_nomi.py --rotto: le copie non si scrivono
        for (auto &c : v.copie) { fnxm_scrivi_v(m, c[j].core, c[j].r, parole[j]); fnxm_scrivi_c(m, c[j].core, c[j].r, 0); }
#endif
    }
    return 0;
}

int fnxn_early(void *nn, const char *text) {
    Nomi *n = (Nomi *)nn;
    try {
        n->read_early(text);
        return 0;
    } catch (Errore &e) {
        n->errore = e.testo;
    }
    n->early.clear();
    return 1;
}

const char *fnxn_no_word(void *nn, int i) {
    Nomi *n = (Nomi *)nn;
    const Voce &v = n->voci[(size_t)i];
    n->errore.clear();
    if (v.image) n->errore = v.nome + ": a memory filled from a file cannot be written from outside";
    else if (n->anticipate > 0) n->errore = v.nome + ": the program has a memory filled from a file and reads done one cycle before: no memory can be written from outside";
    else if (n->early.size() != n->early_registers.size()) n->errore = v.nome + ": the program has reads done one cycle before, and how their addresses are made is not known (fnxn_early)";
    return n->errore.empty() ? nullptr : n->errore.c_str();
}

// writes the entry `voce` of the memory i. A read that the compiler does one cycle before has its word in a register already, so those registers are
// calculated again. Before the write the same calculation must give what they have now: a wrong one stops here instead of giving a wrong value later
int fnxn_scrivi_parola(void *nn, void *m, int i, long voce, const uint16_t *parole) {
    Nomi *n = (Nomi *)nn;
    if (i < 0 || i >= (int)n->voci.size() || n->voci[(size_t)i].tipo != FNXN_MEM) { n->errore = "not a memory"; return 1; }
    const Voce &v = n->voci[(size_t)i];
    if (fnxn_no_word(nn, i)) return 1;
    if (fnxm_parole_stato(m) != n->parole_stato) { n->errore = "the names are not the ones of the program in the engine"; return 1; }
    try {
        if (!n->early.empty()) {
            fnxm_stato(m, n->foto.data());
            std::vector<Bits> was = n->early_values(m);
            for (size_t k = 0; k < was.size(); k++)
                if (compare(was[k], n->now(m, n->early[k].reg))) {
                    n->errore = v.nome + ": not written, the read done one cycle before " + n->voci[(size_t)n->early[k].reg].nome + " has not the word of its address (internal error)";
                    return 1;
                }
        }
        if (fnxm_scrivi_m(m, v.memory, voce, parole)) { n->errore = fnxm_errore(m); return 1; }
        if (n->early.empty()) return 0;
        memcpy(n->foto.data() + v.offset + voce * v.np, parole, sizeof(uint16_t) * (size_t)v.np);
        std::vector<Bits> is = n->early_values(m);
        for (size_t k = 0; k < is.size(); k++) {
            const Voce &r = n->voci[(size_t)n->early[k].reg];
            auto to = [&](const Posto &p, int j) { fnxm_scrivi_v(m, p.core, p.r, (uint16_t)(is[k].x[(size_t)j / 2] >> (16 * (j % 2)))); fnxm_scrivi_c(m, p.core, p.r, 0); };
            for (int j = 0; j < r.np; j++) {
                to(r.padrone[(size_t)j], j);
                for (const auto &copy : r.copie) to(copy[(size_t)j], j);
            }
        }
    } catch (std::string &e) {          // an operation: found before the write, both calculations have the same ones
        n->errore = v.nome + ": " + e;
        return 1;
    }
    return 0;
}

}  // extern "C"
