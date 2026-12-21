// Banco di prova del core RTL (fase 3, P4; docs/rtl-fpga/fase3/PROGETTO-fase3.md §2).
//
// Una libreria condivisa con dentro: la copia v2 del modello C++ (lab/rtl-fpga/fase3/modello/motore.cpp, incluso
// così com'è: le sue funzioni fnxm_* restano, e Python le usa come per veloce.py) e la macchina RTL simulata da
// Verilator (fnx_macchina, una istanza per FPGA). Il banco fa da host: carica il programma con la porta dell'host
// (N1), scrive gli ingressi e consegna gli XSEND fra due Vcycle con la stessa porta.
//
// A ogni Vcycle (br_vcycle):
//   1. host: scrive nel RTL i registri degli ingressi (ISA §6), con i valori che Python ha appena scritto nel modello;
//   2. modello: un Vcycle con la traccia degli effetti;
//   3. RTL: un Vcycle per FPGA; a ogni ciclo legge i segnali veri di scrittura (banco dei registri: porta della
//      pipeline e porta della rete; memoria; buffer degli XSEND) e li mette nella traccia con il ciclo da cui sono
//      visibili (ciclo + 1);
//   4. confronto 1: per ogni ciclo l'insieme degli effetti del RTL è uguale a quello del modello;
//   5. host: legge i buffer degli XSEND con la porta dell'host e consegna le caselle (ISA §5), C = 0;
//   6. confronto 2: tutto lo stato di ogni core (V e C dei 2.048 registri nelle 4 copie del banco, le W parole della
//      memoria) uguale al modello, letto direttamente dalle memorie simulate; ogni `ogni_n1` Vcycle anche con la porta
//      dell'host (N1), che deve dare lo stesso;
//   7. il registro degli errori della macchina è 0 (scontri nella rete, coda del programma vuota, comandi vietati).
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <memory>
#include <sstream>
#include <string>
#include <tuple>
#include <vector>

#include "motore.cpp"
#include "Vfnx_macchina.h"
#include "verilated.h"
#include "verilated_syms.h"

#ifndef CFG_NX
#error "CFG_NX, CFG_NY, CFG_L, CFG_W vengono dalla compilazione (rtl.py)"
#endif

namespace {

constexpr int R = 2048, RN = 256, RETE = R - RN, P = 4096, XD = 4096;
constexpr int NX = CFG_NX, NY = CFG_NY, NC = NX * NY, LC = CFG_L, WC = CFG_W;

// indirizzi della porta dell'host (fnx_macchina.sv)
uint32_t a_core(int c, int sp, int off) { return ((uint32_t)c << 20) | ((uint32_t)sp << 18) | (uint32_t)off; }
constexpr long NPREP = 4;   // cicli di preparazione: il valore di fnx_macchina.sv (rtl.py non lo cambia con -G)
constexpr uint32_t A_VCPL = 0x80000000u, A_AVVIO = 0x80000001u, A_ERR = 0x80000003u;

struct Viste {                       // memorie simulate di un core (accesso diretto, senza cicli)
    const uint32_t *cp[4], *cn[4];   // banco: 4 copie della parte della pipeline (2.048) e della rete (256), 17 bit
    const uint16_t *mem;             // (programma, tabella, buffer degli XSEND: letti con la porta dell'host)
};

using Eff = std::tuple<int, int, int, int, int, int>;   // vis, indice del core nel modello, tipo, chi, valore, riporto

struct Banco {
    Macchina *m;
    VerilatedContext ctx;
    std::vector<std::unique_ptr<Vfnx_macchina>> fpga;
    std::vector<std::vector<Viste>> viste;               // [f][c]
    std::vector<std::vector<int>> idx;                   // [f][c] -> indice del core nel modello, -1 se non c'è
    int ogni_n1 = 1;
    long vc = 0;                                         // Vcycle fatti
    long cicli_rtl = 0;                                  // cicli di clock del RTL (preparazione e porta comprese)
    long letture_n1 = 0;                                 // letture complete con N1
    std::vector<Eff> t_rtl, t_mod;
    std::vector<long> n_xsend;                           // XSEND per Vcycle di ogni core del programma
    std::string errore;

    void tick(Vfnx_macchina &t) {
        t.clk = 0; t.eval();
        t.clk = 1; t.eval();
        cicli_rtl++;
    }
    void scrivi(int f, uint32_t a, uint64_t d) {
        auto &t = *fpga[f];
        t.h_req = 1; t.h_we = 1; t.h_addr = a; t.h_wd = d;
        tick(t);
        t.h_req = 0; t.h_we = 0;
        if (!t.h_ack) throw Errore{"porta dell'host: manca la risposta a una scrittura"};
    }
    uint64_t leggi(int f, uint32_t a) {
        auto &t = *fpga[f];
        t.h_req = 1; t.h_we = 0; t.h_addr = a;
        tick(t);
        t.h_req = 0;
        if (!t.h_ack) throw Errore{"porta dell'host: manca la risposta a una lettura"};
        return t.h_rd;
    }

    template <class T> const T *dati(int f, const std::string &dove, const char *var) {
        std::string nome = "f" + std::to_string(f) + ".fnx_macchina." + dove;
        const VerilatedScope *s = ctx.scopeFind(nome.c_str());
        if (!s) throw Errore{"banco: scope " + nome + " non trovato"};
        VerilatedVar *v = s->varFind(var);
        if (!v) throw Errore{"banco: variabile " + std::string(var) + " non trovata in " + nome};
        return (const T *)v->datap();
    }

    Banco(Macchina *mm, const std::string &parole, int n1) : m(mm), ogni_n1(n1) {
        Programma &p = m->p;
        if (p.Rn != RN || p.R != R || p.NX != NX || p.NY != NY || p.L != LC || p.W != WC)
            throw Errore{"banco: il programma ha parametri diversi dal core costruito (R " + std::to_string(p.R) +
                         ", Rn " + std::to_string(p.Rn) + ", NX " + std::to_string(p.NX) + ", NY " +
                         std::to_string(p.NY) + ", L " + std::to_string(p.L) + ", W " + std::to_string(p.W) + ")"};
        ctx.debug(0);
        for (int f = 0; f < p.F; f++) {
            std::string nome = "f" + std::to_string(f);
            fpga.emplace_back(new Vfnx_macchina(&ctx, nome.c_str()));
            idx.emplace_back(NC, -1);
            viste.emplace_back(NC);
        }
        for (size_t i = 0; i < p.fc.size(); i++) idx[p.fc[i].first][p.fc[i].second] = (int)i;
        for (int f = 0; f < p.F; f++) {
            for (int c = 0; c < NC; c++) {
                std::string co = "g_core[" + std::to_string(c) + "].u_core";
                Viste &v = viste[f][c];
                for (int j = 0; j < 4; j++) {
                    v.cp[j] = dati<uint32_t>(f, co + ".u_rf.cp" + std::to_string(j), "m");
                    v.cn[j] = dati<uint32_t>(f, co + ".u_rf.cn" + std::to_string(j), "m");
                }
                v.mem = dati<uint16_t>(f, co, "mem");
            }
            auto &t = *fpga[f];
            t.rst = 1; tick(t); tick(t); t.rst = 0;
        }
        carica(parole);
    }

    // programma, tabella, valori iniziali, memoria a 0, VCPL: tutto con la porta dell'host (ISA §2 punto 1)
    void carica(const std::string &parole) {
        Programma &p = m->p;
        std::istringstream in(parole);
        std::string tag;
        long n;
        if (!(in >> tag >> n) || tag != "PAROLE") throw Errore{"banco: file delle parole malformato"};
        std::vector<std::vector<std::vector<uint64_t>>> prog(p.F, std::vector<std::vector<uint64_t>>(NC));
        for (long i = 0; i < n; i++) {
            int f, c; long k;
            if (!(in >> f >> c >> k) || f < 0 || f >= p.F || c < 0 || c >= NC || k < 0 || k > P)
                throw Errore{"banco: file delle parole malformato (core)"};
            for (long j = 0; j < k; j++) {
                std::string h;
                if (!(in >> h)) throw Errore{"banco: file delle parole malformato (parola)"};
                prog[f][c].push_back(std::stoull(h, nullptr, 16));
            }
        }
        for (int f = 0; f < p.F; f++) {
            for (int c = 0; c < NC; c++) {
                auto &w = prog[f][c];
                if (!w.empty() && idx[f][c] < 0) throw Errore{"banco: parole per un core che non è nel programma"};
                for (size_t j = 0; j < w.size(); j++) scrivi(f, a_core(c, 2, (int)j), w[j]);
                scrivi(f, a_core(c, 3, 32), w.size());
                int i = idx[f][c];
                for (int j = 0; j < 32; j++) scrivi(f, a_core(c, 3, j), i >= 0 ? p.tabella[i][j] : 0);
                for (int r = 0; r < R; r++) scrivi(f, a_core(c, 0, r), i >= 0 ? m->v(i, r) : 0);   // C = 0
                for (int a = 0; a < WC; a++) scrivi(f, a_core(c, 1, a), 0);
                // un core senza memoria (O8) non può avere LLD/LST
                for (size_t j = 0; j < w.size(); j++) {
                    int op = (int)(w[j] >> 59);
                    if ((op == 21 || op == 22) && !mem_c(c))
                        throw Errore{"banco: LLD/LST nel core " + std::to_string(c) + ", costruito senza memoria (O8)"};
                }
            }
            scrivi(f, A_VCPL, (uint64_t)p.vcpl);
        }
    }
    static bool mem_c(int c) {
#ifdef CFG_SENZA_MEM
        static const int senza[] = {CFG_SENZA_MEM};
        for (int x : senza) if (x == c) return false;
#endif
        (void)c;
        return true;
    }

    void corri_rtl(int f) {
        auto &t = *fpga[f];
        scrivi(f, A_AVVIO, 1);
        long guardia = 0, corsa = 0;
        for (;;) {
            t.clk = 0; t.eval();
            if (t.o_corre) {
                corsa++;
                int vis = (int)t.o_ciclo + 1;
                for (int c = 0; c < NC; c++) {
                    auto campo = [&](auto &x, int w) -> uint32_t {
                        uint32_t v = 0;
                        for (int b = 0; b < w; b++) {
                            int k = c * w + b;
                            v |= (uint32_t)((leggi_bit(x, k)) << b);
                        }
                        return v;
                    };
                    int i = idx[f][c];
                    if (leggi_bit(t.t_wep, c)) {
                        uint32_t d = campo(t.t_wdp, 17);
                        t_rtl.emplace_back(vis, i, 'p', (int)campo(t.t_wap, 11), (int)(d & 0xFFFF), (int)(d >> 16));
                    }
                    if (leggi_bit(t.t_wen, c)) {
                        uint32_t d = campo(t.t_wdn, 17);
                        t_rtl.emplace_back(vis, i, 'n', (int)campo(t.t_wan, 8) + RETE, (int)(d & 0xFFFF), (int)(d >> 16));
                    }
                    if (leggi_bit(t.t_mwe, c))
                        t_rtl.emplace_back(vis, i, 'm', (int)campo(t.t_mwa, 15), (int)campo(t.t_mwd, 16), 0);
                    if (leggi_bit(t.t_xwe, c))
                        t_rtl.emplace_back(vis, i, 'x', (int)campo(t.t_xslot, 16), (int)campo(t.t_xval, 16), 0);
                }
            }
            t.clk = 1; t.eval();
            cicli_rtl++;
            if (t.o_stato == 0) break;
            if (++guardia > (long)m->p.vcpl + 64) throw Errore{"RTL: il Vcycle non finisce"};
        }
        // durata (ISA §2: un Vcycle è VCPL cicli): VCPL cicli di corsa, dopo NPREP di preparazione
        if (corsa != (long)m->p.vcpl || guardia + 1 != (long)m->p.vcpl + NPREP)
            throw Errore{"RTL: Vcycle di " + std::to_string(corsa) + " cicli di corsa e " + std::to_string(guardia + 1) +
                         " in tutto (attesi VCPL = " + std::to_string(m->p.vcpl) + " e VCPL + NPREP)"};
    }

    // bit k di un segnale Verilator (CData/SData/IData/QData o VlWide)
    template <class T> static int leggi_bit(const T &x, int k) {
        if constexpr (std::is_integral<T>::value) return (int)((x >> k) & 1);
        else return (int)((x[k / 32] >> (k % 32)) & 1);
    }

    void confronta_traccia() {
        // il modello dà gli effetti del Vcycle in ordine di emissione, il RTL in ordine di ciclo: si ordinano tutti e due
        t_mod.clear();
        for (auto &e : m->traccia) t_mod.emplace_back(e.vis, e.core, e.tipo, e.chi, e.val, e.carry);
        std::sort(t_mod.begin(), t_mod.end());
        std::sort(t_rtl.begin(), t_rtl.end());
        if (t_mod == t_rtl) return;
        // primo ciclo diverso
        int vis = 1 << 30;
        size_t n = std::min(t_mod.size(), t_rtl.size());
        size_t i = 0;
        while (i < n && t_mod[i] == t_rtl[i]) i++;
        if (i < t_mod.size()) vis = std::min(vis, std::get<0>(t_mod[i]));
        if (i < t_rtl.size()) vis = std::min(vis, std::get<0>(t_rtl[i]));
        auto testo = [&](const std::vector<Eff> &v) {
            std::string s;
            int k = 0;
            for (auto &e : v) {
                if (std::get<0>(e) != vis) continue;
                if (k++ == 8) { s += " ..."; break; }
                int ci = std::get<1>(e);
                s += " [core " + (ci >= 0 ? fc_testo(m->p, ci) : std::string("fuori dal programma")) + " " +
                     (char)std::get<2>(e) + " " + std::to_string(std::get<3>(e)) + " = " +
                     std::to_string(std::get<4>(e)) + " c" + std::to_string(std::get<5>(e)) + "]";
            }
            return s.empty() ? std::string(" nessuno") : s;
        };
        throw Errore{"traccia diversa al ciclo visibile " + std::to_string(vis) + ": modello" + testo(t_mod) +
                     "; RTL" + testo(t_rtl)};
    }

    // ISA §5: caselle lette dai buffer degli XSEND con la porta dell'host, consegnate con C = 0
    void scambi() {
        Programma &p = m->p;
        if (n_xsend.empty()) {
            n_xsend.assign(p.fc.size(), 0);
            for (auto &e : p.em) if (e.op == XSEND) n_xsend[e.core]++;
        }
        std::map<std::pair<int, int>, uint16_t> casella;
        for (int f = 0; f < p.F; f++)
            for (int c = 0; c < NC; c++) {
                long n = (long)leggi(f, a_core(c, 3, 33));
                long atteso = idx[f][c] >= 0 ? n_xsend[idx[f][c]] : 0;   // ogni Vcycle riparte da 0 (ISA §5)
                if (n != atteso)
                    throw Errore{"RTL: il buffer degli XSEND del core " + std::to_string(c) + " (FPGA " +
                                 std::to_string(f) + ") ha " + std::to_string(n) + " voci, il programma ne emette " +
                                 std::to_string(atteso) + " per Vcycle"};
                for (long j = 0; j < n; j++) {
                    uint32_t x = (uint32_t)leggi(f, a_core(c, 3, 4096 + (int)j));
                    casella[{f, (int)(x >> 16)}] = (uint16_t)(x & 0xFFFF);
                }
            }
        for (auto &s : p.scambi) {
            auto it = casella.find({s.f, s.casella});
            if (it == casella.end()) throw Errore{"RTL: casella non scritta (" + std::to_string(s.casella) + ")"};
            for (auto &d : s.dest) {
                auto fc = p.fc[d.core];
                scrivi(fc.first, a_core(fc.second, 0, d.r), it->second);
            }
        }
    }

    // valore {C, V} di un registro dalle 4 copie del banco (devono essere uguali)
    uint32_t reg(const Viste &v, int r, int f, int c) {
        const uint32_t *const *cop = r < RETE ? v.cp : v.cn;
        int a = r < RETE ? r : r - RETE;
        uint32_t x = cop[0][a] & 0x1FFFF;
        for (int j = 1; j < 4; j++)
            if ((cop[j][a] & 0x1FFFF) != x)
                throw Errore{"RTL: copie del banco diverse, FPGA " + std::to_string(f) + " core " + std::to_string(c) +
                             " r" + std::to_string(r)};
        return x;
    }

    void confronta_stato(bool n1) {
        Programma &p = m->p;
        for (int f = 0; f < p.F; f++)
            for (int c = 0; c < NC; c++) {
                const Viste &v = viste[f][c];
                int i = idx[f][c];
                std::string dove = "Vcycle " + std::to_string(vc) + ", FPGA " + std::to_string(f) + " core " +
                                   std::to_string(c);
                for (int r = 0; r < R; r++) {
                    uint32_t x = reg(v, r, f, c);
                    uint32_t atteso = i >= 0 ? ((uint32_t)m->c(i, r) << 16) | m->v(i, r) : 0;
                    if (x != atteso)
                        throw Errore{"stato diverso (" + dove + " r" + std::to_string(r) + "): RTL V " +
                                     std::to_string(x & 0xFFFF) + " C " + std::to_string(x >> 16) + ", modello V " +
                                     std::to_string(atteso & 0xFFFF) + " C " + std::to_string(atteso >> 16)};
                    if (r >= RETE && (v.cp[0][r] & 0x1FFFF) != 0)      // la pipeline non scrive mai lassù
                        throw Errore{"RTL: copia della pipeline scritta sopra 1.791 (" + dove + ")"};
                    if (n1 && leggi(f, a_core(c, 0, r)) != x)
                        throw Errore{"N1: lettura del registro r" + std::to_string(r) + " diversa (" + dove + ")"};
                }
                for (int a = 0; a < WC; a++) {
                    uint16_t x = mem_c(c) ? v.mem[a] : 0;
                    uint16_t atteso = i >= 0 ? m->m(i, a) : 0;
                    if (x != atteso)
                        throw Errore{"memoria diversa (" + dove + " indirizzo " + std::to_string(a) + "): RTL " +
                                     std::to_string(x) + ", modello " + std::to_string(atteso)};
                    if (n1 && mem_c(c) && leggi(f, a_core(c, 1, a)) != x)
                        throw Errore{"N1: lettura della memoria diversa (" + dove + " indirizzo " + std::to_string(a) + ")"};
                }
            }
        if (n1) letture_n1++;
    }

    void vcycle() {
        Programma &p = m->p;
        // 1. ingressi: l'host li scrive tutti fra due Vcycle (ISA §6), C = 0
        for (auto &g : p.ingressi)
            for (auto &posti : g.parole)
                for (auto &x : posti) {
                    auto fc = p.fc[x.core];
                    scrivi(fc.first, a_core(fc.second, 0, x.r), ((uint64_t)m->c(x.core, x.r) << 16) | m->v(x.core, x.r));
                }
        // 2. modello (un suo errore ferma il Vcycle prima del RTL: il programma non è valido)
        bool chiesta = m->traccia_attiva;              // la traccia serve sempre al confronto; a Python solo se chiesta
        m->traccia_attiva = true;
        try {
            m->vcycle();
        } catch (Errore &e) {
            m->traccia_attiva = chiesta;
            m->errore = e.testo;
            throw;
        }
        m->traccia_attiva = chiesta;
        // 3. RTL
        t_rtl.clear();
        for (int f = 0; f < p.F; f++) corri_rtl(f);
        // 4. confronto ciclo per ciclo
        confronta_traccia();
        if (!chiesta) m->traccia.clear();
        // 5. scambio fra FPGA
        scambi();
        // 6. stato intero
        bool n1 = ogni_n1 > 0 && (vc % ogni_n1 == 0);
        confronta_stato(n1);
        // 7. errori della macchina
        for (int f = 0; f < p.F; f++) {
            uint64_t e = leggi(f, A_ERR);
            if (e) throw Errore{"RTL: errori della macchina " + std::to_string(e) + " (FPGA " + std::to_string(f) +
                                "; bit 0 comando vietato, 1 scontro x, 2 scontro y, 3 due arrivi, 4 coda vuota)"};
        }
        vc++;
    }
};

thread_local std::string errore_banco;

}  // namespace

extern "C" {

const char *br_config() {
    static std::string s = "NX " + std::to_string(NX) + " NY " + std::to_string(NY) + " L " + std::to_string(LC) +
                           " W " + std::to_string(WC);
    return s.c_str();
}

// modello già caricato con fnxm_carica; parole: "PAROLE n" e per ogni core "f c k parola_hex..."
void *br_nuovo(void *modello, const char *parole, int ogni_n1) {
    try {
        return new Banco((Macchina *)modello, parole, ogni_n1);
    } catch (Errore &e) {
        errore_banco = e.testo;
    } catch (std::exception &e) {
        errore_banco = std::string("banco: ") + e.what();
    }
    return nullptr;
}
const char *br_errore_nuovo() { return errore_banco.c_str(); }
void br_libera(void *b) { delete (Banco *)b; }

// 0 fatto e uguale; 1 errore del modello (fnxm_errore); 2 differenza o errore del RTL (br_errore)
int br_vcycle(void *bb) {
    Banco *b = (Banco *)bb;
    b->m->errore.clear();
    try {
        b->vcycle();
        return 0;
    } catch (Errore &e) {
        if (!b->m->errore.empty()) return 1;
        b->errore = e.testo;
    } catch (std::exception &e) {
        b->errore = std::string("banco: ") + e.what();
    }
    return 2;
}
// fotografia (P6): per ogni core del programma, nell'ordine del file, R registri {C, V} e W parole di memoria, tutto
// letto con la porta dell'host
long br_foto_n(void *bb) { Banco *b = (Banco *)bb; return (long)b->m->p.fc.size() * (R + WC); }
int br_foto(void *bb, uint32_t *out) {
    Banco *b = (Banco *)bb;
    try {
        size_t k = 0;
        for (auto &fc : b->m->p.fc) {
            for (int r = 0; r < R; r++) out[k++] = (uint32_t)b->leggi(fc.first, a_core(fc.second, 0, r));
            for (int a = 0; a < WC; a++) out[k++] = (uint32_t)b->leggi(fc.first, a_core(fc.second, 1, a));
        }
        return 0;
    } catch (Errore &e) {
        b->errore = e.testo;
    }
    return 2;
}
// ripristino di una fotografia: l'host la scrive nel RTL con la porta; il modello prende lo stesso stato
int br_ripristina(void *bb, const uint32_t *in) {
    Banco *b = (Banco *)bb;
    try {
        size_t k = 0;
        for (size_t i = 0; i < b->m->p.fc.size(); i++) {
            auto fc = b->m->p.fc[i];
            for (int r = 0; r < R; r++, k++) {
                b->scrivi(fc.first, a_core(fc.second, 0, r), in[k] & 0x1FFFF);
                b->m->v((int)i, r) = (uint16_t)(in[k] & 0xFFFF);
                b->m->c((int)i, r) = (uint8_t)((in[k] >> 16) & 1);
            }
            for (int a = 0; a < WC; a++, k++) {
                b->scrivi(fc.first, a_core(fc.second, 1, a), in[k] & 0xFFFF);
                b->m->m((int)i, a) = (uint16_t)(in[k] & 0xFFFF);
            }
        }
        b->confronta_stato(false);
        return 0;
    } catch (Errore &e) {
        b->errore = e.testo;
    }
    return 2;
}
// comando dell'host a motore in corsa (P6): parte un Vcycle del solo RTL (il modello non lo vede: dopo questa prova
// la macchina non serve più), dopo `quando` cicli l'host scrive `d` in `a` e poi legge `a`; finito il Vcycle rilegge `a`
// a motore fermo. Con `solo_lettura` l'host non scrive, legge soltanto. Uscite: valore letto durante la corsa, valore
// dopo, registro degli errori.
int br_comando_in_corsa(void *bb, int f, unsigned a, unsigned long long d, int quando, int solo_lettura,
                        long long *in_corsa, long long *dopo, long long *err) {
    Banco *b = (Banco *)bb;
    try {
        auto &t = *b->fpga[f];
        b->scrivi(f, A_AVVIO, 1);
        for (int i = 0; i < quando; i++) b->tick(t);
        if (!solo_lettura) b->scrivi(f, a, d);
        *in_corsa = (long long)b->leggi(f, a);
        long guardia = 0;
        while (t.o_stato != 0) {
            b->tick(t);
            if (++guardia > (long)b->m->p.vcpl + 64) throw Errore{"RTL: il Vcycle non finisce"};
        }
        *dopo = (long long)b->leggi(f, a);
        *err = (long long)b->leggi(f, A_ERR);
        return 0;
    } catch (Errore &e) {
        b->errore = e.testo;
    }
    return 2;
}

// lettura completa dello stato con la porta dell'host (N1), fuori da un Vcycle (per esempio dopo l'ultimo)
int br_confronta_n1(void *bb) {
    Banco *b = (Banco *)bb;
    try {
        b->confronta_stato(true);
        return 0;
    } catch (Errore &e) {
        b->errore = e.testo;
    }
    return 2;
}
const char *br_errore(void *b) { return ((Banco *)b)->errore.c_str(); }
long br_cicli_rtl(void *b) { return ((Banco *)b)->cicli_rtl; }
long br_letture_n1(void *b) { return ((Banco *)b)->letture_n1; }

// porta dell'host, per le prove di N1 (P6)
long long br_leggi(void *b, int f, unsigned a) {
    try { return (long long)((Banco *)b)->leggi(f, a); } catch (Errore &) { return -1; }
}
int br_scrivi(void *b, int f, unsigned a, unsigned long long d) {
    try { ((Banco *)b)->scrivi(f, a, d); return 0; } catch (Errore &) { return 1; }
}

}  // extern "C"
