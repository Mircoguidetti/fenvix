// Modello C++ dell'ISA v4, un Vcycle alla volta (V = 1). docs/rtl-fpga/core-v4/PROGETTO-core-v4.md §3.
//
// Esegue un Vcycle intero di tutte le FPGA, in tempo logico, e tiene ogni effetto (core, tipo, posto, valore, ciclo di
// emissione, latenza) e ogni lotto: servono al banco RTL. Le regole dell'ISA le controlla prima, sullo stesso programma,
// `isa-v4/modello_v4.py`; qui restano i controlli che dipendono dai dati e che cambierebbero il risultato in silenzio
// (indirizzo fuori dalla memoria, LLD con una LST in volo). Si prova contro il modello Python (`prove_modello.py`).
//
// In un programma valido con V = 1 nessuno legge un registro con una scrittura in volo e nessun effetto passa la fine del
// periodo (ISA §2.2): quindi gli effetti di un ciclo si applicano subito, dopo che tutti i core hanno letto.
#include <algorithm>
#include <cstdint>
#include <cstring>
#include <deque>
#include <map>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

namespace {

struct Errore { std::string testo; };

enum Codice { NOP, SET, ADD, ADDC, SUB, SUBB, GETC, MUL, MULH, AND_, OR_, XOR_, SHL, SHR, SRA, FSHR, SLICE, SEQ, SLTU,
              SLTS, MUX, LLD, LST, SEND, XSEND, XRCV, LUT = 30 };
enum Tipo { STATO, INGRESSO, FERMATA, USCITA };
constexpr int R = 2048, RN = 256, RETE = R - RN;
constexpr int RC = 4096;                                    // registers of the lane (CORSIA-v4.md), which is core NX * NY

struct Istruzione { int t, op, rd, a, b, c, d, x, core, dove, lat; };     // core: indice locale; dove: core che riceve; written at the end of t + lat - 1
struct Voce { int casella; std::vector<std::pair<int, int>> posti; };
struct Lotto { int tipo, da, a, loc_a, loc_da; std::vector<Voce> voci; };

// effetti di un Vcycle di una FPGA, uno per istruzione (stesso indice): valore {C, V}; per una LST l'indirizzo e il predicato
struct Atteso {
    std::vector<uint32_t> val;
    std::vector<uint16_t> chi;
    std::vector<uint8_t> scrive;
};
struct Vcycle {
    std::vector<Atteso> fpga;
    std::vector<std::vector<uint16_t>> lotti;                // [lotto globale]: parole nell'ordine delle voci
    int parola = -1;                                         // fermata, -1 se il programma non l'ha
};

struct Fpga {
    std::vector<Istruzione> ist;                             // in ordine di ciclo
    std::vector<std::vector<uint16_t>> V, M;                 // [core]
    std::vector<std::vector<uint8_t>> C;
    std::vector<std::vector<uint16_t>> K;                    // cassetta: 2 * posto + copia
    std::vector<int> Rd;
    std::vector<std::vector<uint16_t>> tab;
    std::vector<std::vector<int64_t>> volo;                  // per indirizzo: ciclo da cui l'ultima LST si vede
};

struct Modello {
    int F, NX, NY, NC, L, vcpl, Rnd, CP, Q, W;
    int Lf = 0, Sc = 0;                                      // latency and crossing of the lane; 0: the program has none
    bool ferma;
    std::vector<Fpga> f;
    std::vector<Lotto> lotti;
    std::vector<std::vector<std::vector<std::pair<int, int>>>> voci_di;     // [f][casella] -> (lotto, voce)
    uint32_t j = 0;
    int64_t fatti = 0;                                       // Vcycle eseguiti, per il controllo delle LST
    std::deque<Vcycle> storia;                               // storia[0] è il Vcycle `j_storia`
    uint32_t j_storia = 0;
    std::string errore;

    explicit Modello(const int64_t *p, long n) {
        const int64_t *fine = p + n;
        auto g = [&]() -> int64_t { if (p >= fine) throw Errore{"modello: blocco troppo corto"}; return *p++; };
        F = (int)g(); NX = (int)g(); NY = (int)g(); L = (int)g(); vcpl = (int)g(); Rnd = (int)g(); CP = (int)g();
        Q = (int)g(); W = (int)g(); ferma = g() != 0;
        long nc = g(), nl = g();
        NC = NX * NY;
        Lf = L >> 8 & 255; Sc = L >> 16; L &= 255;
        f.resize(F);
        voci_di.assign(F, std::vector<std::vector<std::pair<int, int>>>(65536));
        for (auto &x : f) {
            x.V.assign(NC, std::vector<uint16_t>(R, 0));
            x.C.assign(NC, std::vector<uint8_t>(R, 0));
            x.M.assign(NC, std::vector<uint16_t>(W, 0));
            x.K.assign(NC, std::vector<uint16_t>(2 * CP, 0));
            x.volo.assign(NC, std::vector<int64_t>(W, 0));
            x.tab.assign(NC, std::vector<uint16_t>(32, 0));
            x.Rd.assign(NC, 0);
            if (Lf) {                                        // no memory and no mailbox
                x.V.emplace_back(RC, 0); x.C.emplace_back(RC, 0); x.tab.emplace_back(32, 0); x.Rd.push_back(0);
                x.M.emplace_back(); x.K.emplace_back(); x.volo.emplace_back();
            }
        }
        for (long i = 0; i < nc; i++) {
            Fpga &x = f.at(g());
            int c = (int)g();
            x.Rd[c] = (int)g();
            for (int q = 0; q < 32; q++) x.tab[c][q] = (uint16_t)g();
            for (long k = g(); k > 0; k--) { int r = (int)g(); x.V[c].at(r) = (uint16_t)g(); }
            for (long k = g(); k > 0; k--) { int q = (int)g(); x.K[c].at(2 * q) = (uint16_t)g(); }
            for (long k = g(); k > 0; k--) {
                Istruzione y;
                y.t = (int)g(); y.op = (int)g(); y.rd = (int)g(); y.a = (int)g(); y.b = (int)g(); y.c = (int)g();
                y.d = (int)g(); y.x = (int)g();
                y.core = c; y.dove = y.op == SEND ? y.x : c;
                y.lat = c == NC ? Lf + 1 + (y.op == SEND ? Sc : 0) : y.op != SEND ? L : L + 1 + (y.x == NC ? Sc : salti(c, y.x));
                x.ist.push_back(y);
            }
        }
        for (auto &x : f)
            std::stable_sort(x.ist.begin(), x.ist.end(), [](const Istruzione &a, const Istruzione &b) { return a.t < b.t; });
        for (long i = 0; i < nl; i++) {
            Lotto y;
            y.tipo = (int)g(); y.da = (int)g(); y.a = (int)g(); y.loc_a = (int)g(); y.loc_da = (int)g();
            for (long k = g(); k > 0; k--) {
                Voce z;
                z.casella = (int)g();
                for (long q = g(); q > 0; q--) { int c = (int)g(); z.posti.emplace_back(c, (int)g()); }
                if (y.da >= 0) voci_di[y.da][z.casella].emplace_back((int)i, (int)y.voci.size());
                y.voci.push_back(z);
            }
            lotti.push_back(y);
        }
        if (p != fine) throw Errore{"modello: blocco troppo lungo"};
    }
    int salti(int a, int b) const { return (b % NX - a % NX + NX) % NX + (b / NX - a / NX + NY) % NY; }

    // ISA §2.3: il fisico si decide all'emissione, con il j del periodo
    static bool doppio(const Fpga &x, int c, int r, int Rnd) { return r >= RETE ? r < RETE + Rnd : r < x.Rd[c]; }
    int fisico(const Fpga &x, int c, int r) const { return doppio(x, c, r, Rnd) ? r ^ (int)(j & 1) : r; }

    // valore {C, V} dell'istruzione; `ind` è l'indirizzo di una LLD o LST
    uint32_t calcola(const Istruzione &y, const Fpga &x, int &ind) const {
        const auto &V = x.V[y.core];
        const auto &C = x.C[y.core];
        int ra = fisico(x, y.core, y.a), rb = fisico(x, y.core, y.b), rc = fisico(x, y.core, y.c), rd = fisico(x, y.core, y.d);
        uint32_t a = V[ra], b = V[rb], c = V[rc], d = V[rd], k = (uint32_t)y.x;
        auto s = [](uint32_t v) { return (int32_t)(int16_t)v; };
        switch (y.op) {
        case SET: return k;
        case ADD: return (a + b) & 0x1FFFF;
        case ADDC: return (a + b + C[rc]) & 0x1FFFF;
        case SUB: return ((a - b) & 0xFFFF) | (uint32_t)(a < b) << 16;
        case SUBB: { uint32_t q = b + C[rc]; return ((a - q) & 0xFFFF) | (uint32_t)(a < q) << 16; }
        case GETC: return C[ra];
        case MUL: return (a * b) & 0xFFFF;
        case MULH: return (a * b) >> 16;
        case AND_: return a & b;
        case OR_: return a | b;
        case XOR_: return a ^ b;
        case SHL: return (a << k) & 0xFFFF;
        case SHR: return a >> k;
        case SRA: return (uint32_t)(s(a) >> k) & 0xFFFF;
        case FSHR: return ((b << 16 | a) >> k) & 0xFFFF;
        case SLICE: return (a >> (k & 255)) & ((1u << (k >> 8)) - 1);
        case SEQ: return a == b;
        case SLTU: return a < b;
        case SLTS: return s(a) < s(b);
        case MUX: return c & 1 ? a : b;
        case LUT: {
            uint32_t t = x.tab[y.core][k], r = 0;
            for (int i = 0; i < 16; i++)
                r |= (t >> ((a >> i & 1) | (b >> i & 1) << 1 | (c >> i & 1) << 2 | (d >> i & 1) << 3) & 1) << i;
            return r;
        }
        case LLD:
        case LST:
            ind = (int)(k + a);
            if (ind >= W) throw Errore{dove(y) + ": indirizzo " + std::to_string(ind) + " fuori dalla memoria"};
            if (y.op == LLD) {
                if (x.volo[y.core][ind] > fatti * vcpl + y.t) throw Errore{dove(y) + ": LLD con una LST in volo"};
                return x.M[y.core][ind];
            }
            return b;
        case XRCV: return x.K[y.core][2 * k + (j & 1)];
        case SEND: case XSEND: return a;
        }
        throw Errore{dove(y) + ": codice sconosciuto"};
    }
    std::string dove(const Istruzione &y) const {
        return "Vcycle " + std::to_string(j) + " core " + std::to_string(y.core) + " ciclo " + std::to_string(y.t);
    }

    // un Vcycle di tutte le FPGA. `ingressi`: per ogni lotto di ingresso, in ordine, una parola per voce (nullptr: fermi)
    void vcycle(const uint16_t *ingressi) {
        if (storia.empty()) j_storia = j;
        storia.emplace_back();
        Vcycle &v = storia.back();
        v.fpga.resize(F);
        v.lotti.resize(lotti.size());
        for (size_t i = 0; i < lotti.size(); i++) {
            v.lotti[i].resize(lotti[i].voci.size());
            if (lotti[i].tipo == INGRESSO && ingressi) {
                for (auto &w : v.lotti[i]) w = *ingressi++;
                consegna((int)i, v.lotti[i], j & 1);
            }
        }
        for (int q = 0; q < F; q++) esegui(q, v);
        for (size_t i = 0; i < lotti.size(); i++) {
            if (lotti[i].tipo == STATO) consegna((int)i, v.lotti[i], (j + 1) & 1);
            if (lotti[i].tipo == FERMATA) v.parola = v.lotti[i][0];
        }
        j++;
        fatti++;
    }
    void consegna(int i, const std::vector<uint16_t> &val, int copia) {
        for (size_t k = 0; k < val.size(); k++)
            for (auto &z : lotti[i].voci[k].posti) f[lotti[i].a].K[z.first][2 * z.second + copia] = val[k];
    }
    void esegui(int q, Vcycle &v) {
        Fpga &x = f[q];
        Atteso &e = v.fpga[q];
        size_t n = x.ist.size();
        e.val.resize(n); e.chi.assign(n, 0); e.scrive.assign(n, 1);
        for (size_t i = 0, k; i < n; i = k) {
            for (k = i; k < n && x.ist[k].t == x.ist[i].t; k++) {          // prima tutti leggono
                const Istruzione &y = x.ist[k];
                int ind = 0;
                e.val[k] = calcola(y, x, ind);
                if (y.op == LST) {
                    e.chi[k] = (uint16_t)ind;
                    e.scrive[k] = x.V[y.core][fisico(x, y.core, y.c)] & 1;
                } else if (y.op == XSEND) {
                    e.chi[k] = (uint16_t)y.x;
                } else {
                    e.chi[k] = (uint16_t)(doppio(x, y.dove, y.rd, Rnd) ? y.rd ^ (int)(j & 1) : y.rd);
                }
            }
            for (size_t h = i; h < k; h++) {                               // poi tutti scrivono
                const Istruzione &y = x.ist[h];
                if (y.op == LST) {
                    x.volo[y.core][e.chi[h]] = fatti * vcpl + y.t + L;
                    if (e.scrive[h]) x.M[y.core][e.chi[h]] = (uint16_t)e.val[h];
                } else if (y.op == XSEND) {
                    for (auto &z : voci_di[q][y.x]) v.lotti[z.first][z.second] = (uint16_t)e.val[h];
                } else {
                    x.V[y.dove][e.chi[h]] = (uint16_t)e.val[h];
                    x.C[y.dove][e.chi[h]] = (uint8_t)(e.val[h] >> 16);
                }
            }
        }
    }
};

template <class T, class G> T protetto(Modello *m, T male, G g) {
    try { return g(); }
    catch (Errore &e) { m->errore = e.testo; }
    catch (std::exception &e) { m->errore = std::string("modello: ") + e.what(); }
    return male;
}
thread_local std::string errore_nuovo;

}  // namespace

extern "C" {

void *m4_nuovo(const int64_t *blocco, long n) {
    try { return new Modello(blocco, n); }
    catch (Errore &e) { errore_nuovo = e.testo; }
    catch (std::exception &e) { errore_nuovo = std::string("modello: ") + e.what(); }
    return nullptr;
}
const char *m4_errore_nuovo() { return errore_nuovo.c_str(); }
const char *m4_errore(void *m) { return ((Modello *)m)->errore.c_str(); }
void m4_libera(void *m) { delete (Modello *)m; }
int m4_vcycle(void *mm, const uint16_t *ingressi) {
    Modello *m = (Modello *)mm;
    return protetto(m, 1, [&] { m->vcycle(ingressi); return 0; });
}
void m4_dimentica(void *m) { ((Modello *)m)->storia.clear(); }
int m4_parola(void *m) { auto &s = ((Modello *)m)->storia; return s.empty() ? -1 : s.back().parola; }
// parole di un lotto nell'ultimo Vcycle
int m4_lotto(void *mm, int i, uint16_t *out) {
    Modello *m = (Modello *)mm;
    if (m->storia.empty()) return -1;
    auto &v = m->storia.back().lotti.at(i);
    std::copy(v.begin(), v.end(), out);
    return (int)v.size();
}
uint32_t m4_j(void *m) { return ((Modello *)m)->j; }
void m4_scrivi_j(void *m, uint32_t j) { ((Modello *)m)->j = j; ((Modello *)m)->storia.clear(); }
uint32_t m4_reg(void *m, int f, int c, int r) {
    Fpga &x = ((Modello *)m)->f.at(f);
    return (uint32_t)x.C.at(c).at(r) << 16 | x.V[c][r];
}
void m4_scrivi_reg(void *m, int f, int c, int r, uint32_t v) {
    Fpga &x = ((Modello *)m)->f.at(f);
    x.V.at(c).at(r) = (uint16_t)v; x.C[c][r] = (uint8_t)(v >> 16 & 1);
}
int m4_mem(void *m, int f, int c, int a) { return ((Modello *)m)->f.at(f).M.at(c).at(a); }
void m4_scrivi_mem(void *m, int f, int c, int a, int v) { ((Modello *)m)->f.at(f).M.at(c).at(a) = (uint16_t)v; }
int m4_cas(void *m, int f, int c, int q) { return ((Modello *)m)->f.at(f).K.at(c).at(q); }
void m4_scrivi_cas(void *m, int f, int c, int q, int v) { ((Modello *)m)->f.at(f).K.at(c).at(q) = (uint16_t)v; }

}  // extern "C"
