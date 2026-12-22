// Banco di prova della CL (fase 3, P9; docs/rtl-fpga/fase3/P9-shell-F2-piano.md §3.5). Copia di banco.cpp: la
// macchina RTL è dentro la CL (fnx_cl.sv) e l'host ci arriva solo dalle interfacce della shell, attraverso il programma
// dell'host (lab/rtl-fpga/fase3/host/fnx_host.c) e la shell finta (piattaforma_cl.cpp): OCL e PCIS (XDMA, BAR4).
//
// A ogni Vcycle (br_vcycle), come in banco.cpp:
//   1. host: scrive gli ingressi (ISA §6) con l'OCL;
//   2. modello: un Vcycle con la traccia degli effetti;
//   3. RTL: fnxh_vcycle per FPGA (avvio e attesa via OCL); la traccia si legge dai segnali della macchina a ogni
//      ciclo, chiunque faccia andare il clock; la durata si conta dallo stato (NPREP cicli di preparazione, VCPL di corsa);
//   4. confronto 1 ciclo per ciclo (confronta_traccia, uguale a banco.cpp);
//   5. host: legge i buffer degli XSEND con fnxh_xsend (numero con l'OCL, voci con XDMA) e consegna le caselle;
//   6. confronto 2: lo stato letto dalle memorie simulate (confronta_stato, uguale a banco.cpp; ogni `ogni_n1` Vcycle
//      anche con l'OCL parola per parola), e ogni Vcycle tutto lo stato letto con XDMA (confronta_dma);
//   7. errori della macchina e della CL a 0; nessun errore della shell finta (protocollo, 8 µs).
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <map>
#include <memory>
#include <sstream>
#include <string>
#include <tuple>
#include <vector>

#include "motore.cpp"
#include "Vfnx_cl.h"
#include "verilated.h"
#include "verilated_syms.h"
#include "piattaforma_cl.h"
#include "fnx_host.h"
#include "fnx_cl_mappa.h"
#include "piattaforma.h"

#ifndef CFG_NX
#error "CFG_NX, CFG_NY, CFG_L, CFG_W vengono dalla compilazione (rtl_cl.py)"
#endif

namespace {

constexpr int R = 2048, RN = 256, RETE = R - RN, P = 4096, XD = 4096;
constexpr int NX = CFG_NX, NY = CFG_NY, NC = NX * NY, LC = CFG_L, WC = CFG_W;

uint32_t a_core(int c, int sp, int off) { return ((uint32_t)c << 20) | ((uint32_t)sp << 18) | (uint32_t)off; }
constexpr long NPREP = 4;   // cicli di preparazione: il valore di fnx_macchina.sv
constexpr uint64_t TEMPO_NS = 400000000ull;   // tempo massimo dell'host per un Vcycle o un'attesa (simulato)

struct Viste {                       // memorie simulate di un core (accesso diretto, senza cicli)
    const uint32_t *cp[4], *cn[4];
    const uint16_t *mem;
};

using Eff = std::tuple<int, int, int, int, int, int>;   // vis, indice del core nel modello, tipo, chi, valore, riporto

const char *testo_fnxh(int e) {
    switch (e) {
        case FNXH_OK: return "ok";
        case FNXH_EPIATTAFORMA: return "chiamata della piattaforma fallita";
        case FNXH_ETEMPO: return "tempo massimo passato";
        case FNXH_EAVVIO: return "avvio rifiutato o Vcycle non contato";
        case FNXH_ECL: return "errori della CL";
        case FNXH_EMACCHINA: return "errori della macchina";
        case FNXH_EID: return "identità della CL sbagliata";
        default: return "argomenti sbagliati";
    }
}

struct Banco {
    Macchina *m;
    VerilatedContext ctx;
    std::vector<std::unique_ptr<Vfnx_cl>> fpga;
    std::vector<Vfnx_cl *> puntatori;
    std::vector<std::vector<Viste>> viste;               // [f][c]
    std::vector<std::vector<int>> idx;                   // [f][c] -> indice del core nel modello, -1 se non c'è
    int ogni_n1 = 1;
    int ogni_dma = 1;
    long vc = 0;
    long cicli_rtl = 0;
    long letture_n1 = 0;
    std::vector<Eff> t_rtl, t_mod;
    std::vector<long> n_xsend;
    std::vector<long> prep, corsa;                       // cicli di preparazione e di corsa dall'ultimo azzeramento
    std::string errore;

    void tick(int f) {
        auto &t = *fpga[f];
        t.clk = 0; t.eval();
        if (t.o_stato == 1) prep[f]++;
        if (t.o_corre) {
            corsa[f]++;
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
    }
    static void tick_c(void *b, int f) { ((Banco *)b)->tick(f); }

    void ok(int e, const std::string &cosa) {
        if (e == FNXH_OK) return;
        std::string s = "host: " + cosa + ": " + testo_fnxh(e);
        if (*finta_errore()) s += " (shell finta: " + std::string(finta_errore()) + ")";
        throw Errore{s};
    }
    void scrivi(int f, uint32_t a, uint64_t d) { ok(fnxh_scrivi(f, a, d), "scrittura OCL"); }
    uint64_t leggi(int f, uint32_t a) {
        uint64_t d = 0;
        ok(fnxh_leggi(f, a, &d), "lettura OCL");
        return d;
    }

    template <class T> const T *dati(int f, const std::string &dove, const char *var) {
        std::string nome = "f" + std::to_string(f) + ".fnx_cl.u_m." + dove;
        const VerilatedScope *s = ctx.scopeFind(nome.c_str());
        if (!s) throw Errore{"banco: scope " + nome + " non trovato"};
        VerilatedVar *v = s->varFind(var);
        if (!v) throw Errore{"banco: variabile " + std::string(var) + " non trovata in " + nome};
        return (const T *)v->datap();
    }

    Banco(Macchina *mm, const std::string &parole, int n1, int ndma, uint64_t seme) : m(mm), ogni_n1(n1), ogni_dma(ndma) {
        Programma &p = m->p;
        if (p.Rn != RN || p.R != R || p.NX != NX || p.NY != NY || p.L != LC || p.W != WC)
            throw Errore{"banco: il programma ha parametri diversi dal core costruito"};
        ctx.debug(0);
        for (int f = 0; f < p.F; f++) {
            std::string nome = "f" + std::to_string(f);
            fpga.emplace_back(new Vfnx_cl(&ctx, nome.c_str()));
            puntatori.push_back(fpga.back().get());
            idx.emplace_back(NC, -1);
            viste.emplace_back(NC);
        }
        prep.assign(p.F, 0); corsa.assign(p.F, 0);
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
            t.rst_n = 0; tick(f); tick(f); t.rst_n = 1; tick(f);
        }
        finta_collega(p.F, puntatori.data(), &Banco::tick_c, this);
        finta_opzioni(seme, 0);
        ok(fnxh_apri(p.F), "apertura");
        carica(parole);
    }

    // programma, tabella, valori iniziali, memoria a 0, VCPL: con fnxh_carica_core (XDMA) e l'OCL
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
                int i = idx[f][c];
                std::vector<uint16_t> tab(32, 0);
                std::vector<uint32_t> reg(R, 0);
                if (i >= 0) {
                    for (int j = 0; j < 32; j++) tab[j] = (uint16_t)p.tabella[i][j];
                    for (int r = 0; r < R; r++) reg[r] = m->v(i, r);      // C = 0
                }
                ok(fnxh_carica_core(f, c, w.data(), w.size(), tab.data(), reg.data(), WC), "caricamento");
                for (size_t j = 0; j < w.size(); j++) {
                    int op = (int)(w[j] >> 59);
                    if ((op == 21 || op == 22) && !mem_c(c))
                        throw Errore{"banco: LLD/LST nel core " + std::to_string(c) + ", costruito senza memoria (O8)"};
                }
            }
            ok(fnxh_macch_scrivi(f, M_VCPL, (uint32_t)p.vcpl), "VCPL");
        }
        controlla_finta();
    }
    static bool mem_c(int c) {
#ifdef CFG_SENZA_MEM
        static const int senza[] = {CFG_SENZA_MEM};
        for (int x : senza) if (x == c) return false;
#endif
        (void)c;
        return true;
    }

    void controlla_finta() {
        if (*finta_errore()) throw Errore{std::string("shell finta: ") + finta_errore()};
    }

    void corri_rtl(int f) {
        prep[f] = 0; corsa[f] = 0;
        ok(fnxh_vcycle(f, TEMPO_NS), "Vcycle");
        // durata (ISA §2: un Vcycle è VCPL cicli): VCPL cicli di corsa, dopo NPREP di preparazione
        if (corsa[f] != (long)m->p.vcpl || prep[f] != NPREP)
            throw Errore{"RTL: Vcycle di " + std::to_string(corsa[f]) + " cicli di corsa e " + std::to_string(prep[f]) +
                         " di preparazione (attesi VCPL = " + std::to_string(m->p.vcpl) + " e NPREP)"};
    }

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

    // ISA §5: caselle lette dai buffer degli XSEND (fnxh_xsend: numero con l'OCL, voci con XDMA), consegnate con C = 0
    void scambi() {
        Programma &p = m->p;
        if (n_xsend.empty()) {
            n_xsend.assign(p.fc.size(), 0);
            for (auto &e : p.em) if (e.op == XSEND) n_xsend[e.core]++;
        }
        std::map<std::pair<int, int>, uint16_t> casella;
        std::vector<uint32_t> voci(XD);
        for (int f = 0; f < p.F; f++)
            for (int c = 0; c < NC; c++) {
                size_t n = 0;
                ok(fnxh_xsend(f, c, voci.data(), voci.size(), &n), "buffer degli XSEND");
                long atteso = idx[f][c] >= 0 ? n_xsend[idx[f][c]] : 0;
                if ((long)n != atteso)
                    throw Errore{"RTL: il buffer degli XSEND del core " + std::to_string(c) + " (FPGA " +
                                 std::to_string(f) + ") ha " + std::to_string(n) + " voci, il programma ne emette " +
                                 std::to_string(atteso) + " per Vcycle"};
                for (size_t j = 0; j < n; j++) casella[{f, (int)(voci[j] >> 16)}] = (uint16_t)(voci[j] & 0xFFFF);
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

    // tutto lo stato di ogni core letto con XDMA (registri e memoria), uguale alle memorie simulate
    void confronta_dma() {
        Programma &p = m->p;
        std::vector<uint64_t> b(std::max(R, WC));
        for (int f = 0; f < p.F; f++)
            for (int c = 0; c < NC; c++) {
                const Viste &v = viste[f][c];
                std::string dove = "Vcycle " + std::to_string(vc) + ", FPGA " + std::to_string(f) + " core " +
                                   std::to_string(c);
                ok(fnxh_leggi_blocco(f, a_core(c, 0, 0), b.data(), R), "lettura dei registri");
                for (int r = 0; r < R; r++)
                    if (b[r] != reg(v, r, f, c))
                        throw Errore{"XDMA: lettura del registro r" + std::to_string(r) + " diversa (" + dove + ")"};
                ok(fnxh_leggi_blocco(f, a_core(c, 1, 0), b.data(), WC), "lettura della memoria");
                for (int a = 0; a < WC; a++)
                    if (b[a] != (uint64_t)(mem_c(c) ? v.mem[a] : 0))
                        throw Errore{"XDMA: lettura della memoria diversa (" + dove + " indirizzo " + std::to_string(a) + ")"};
            }
    }

    void vcycle() {
        Programma &p = m->p;
        for (auto &g : p.ingressi)
            for (auto &posti : g.parole)
                for (auto &x : posti) {
                    auto fc = p.fc[x.core];
                    scrivi(fc.first, a_core(fc.second, 0, x.r), ((uint64_t)m->c(x.core, x.r) << 16) | m->v(x.core, x.r));
                }
        bool chiesta = m->traccia_attiva;
        m->traccia_attiva = true;
        try {
            m->vcycle();
        } catch (Errore &e) {
            m->traccia_attiva = chiesta;
            m->errore = e.testo;
            throw;
        }
        m->traccia_attiva = chiesta;
        t_rtl.clear();
        for (int f = 0; f < p.F; f++) corri_rtl(f);
        confronta_traccia();
        if (!chiesta) m->traccia.clear();
        scambi();
        bool n1 = ogni_n1 > 0 && (vc % ogni_n1 == 0);
        confronta_stato(n1);
        if (ogni_dma > 0 && (vc % ogni_dma == 0)) confronta_dma();
        for (int f = 0; f < p.F; f++) {
            uint32_t em = 0, ec = 0;
            ok(fnxh_errori(f, &em, &ec), "errori");
            if (em || ec) throw Errore{"RTL: errori della macchina " + std::to_string(em) + " e della CL " +
                                       std::to_string(ec) + " (FPGA " + std::to_string(f) + ")"};
        }
        controlla_finta();
        vc++;
    }
};

thread_local std::string errore_banco;

}  // namespace

extern "C" {

const char *br_config() {
    static std::string s = "CL NX " + std::to_string(NX) + " NY " + std::to_string(NY) + " L " + std::to_string(LC) +
                           " W " + std::to_string(WC);
    return s.c_str();
}

void *br_nuovo(void *modello, const char *parole, int ogni_n1, int ogni_dma, unsigned long long seme) {
    try {
        return new Banco((Macchina *)modello, parole, ogni_n1, ogni_dma, seme);
    } catch (Errore &e) {
        errore_banco = e.testo;
    } catch (std::exception &e) {
        errore_banco = std::string("banco: ") + e.what();
    }
    return nullptr;
}
const char *br_errore_nuovo() { return errore_banco.c_str(); }
void br_libera(void *b) { delete (Banco *)b; }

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
// fotografia: per ogni core del programma R registri {C, V} e W parole di memoria, lette con XDMA
long br_foto_n(void *bb) { Banco *b = (Banco *)bb; return (long)b->m->p.fc.size() * (R + WC); }
int br_foto(void *bb, uint32_t *out) {
    Banco *b = (Banco *)bb;
    try {
        size_t k = 0;
        std::vector<uint64_t> x(std::max(R, WC));
        for (auto &fc : b->m->p.fc) {
            b->ok(fnxh_leggi_blocco(fc.first, a_core(fc.second, 0, 0), x.data(), R), "fotografia");
            for (int r = 0; r < R; r++) out[k++] = (uint32_t)x[r];
            b->ok(fnxh_leggi_blocco(fc.first, a_core(fc.second, 1, 0), x.data(), WC), "fotografia");
            for (int a = 0; a < WC; a++) out[k++] = (uint32_t)x[a];
        }
        return 0;
    } catch (Errore &e) {
        b->errore = e.testo;
    }
    return 2;
}
// ripristino: l'host la scrive con XDMA; il modello prende lo stesso stato
int br_ripristina(void *bb, const uint32_t *in) {
    Banco *b = (Banco *)bb;
    try {
        size_t k = 0;
        std::vector<uint64_t> x(std::max(R, WC));
        for (size_t i = 0; i < b->m->p.fc.size(); i++) {
            auto fc = b->m->p.fc[i];
            for (int r = 0; r < R; r++, k++) {
                x[r] = in[k] & 0x1FFFF;
                b->m->v((int)i, r) = (uint16_t)(in[k] & 0xFFFF);
                b->m->c((int)i, r) = (uint8_t)((in[k] >> 16) & 1);
            }
            b->ok(fnxh_scrivi_blocco(fc.first, a_core(fc.second, 0, 0), x.data(), R), "ripristino");
            for (int a = 0; a < WC; a++, k++) {
                x[a] = in[k] & 0xFFFF;
                b->m->m((int)i, a) = (uint16_t)(in[k] & 0xFFFF);
            }
            b->ok(fnxh_scrivi_blocco(fc.first, a_core(fc.second, 1, 0), x.data(), WC), "ripristino");
        }
        b->confronta_stato(false);
        return 0;
    } catch (Errore &e) {
        b->errore = e.testo;
    }
    return 2;
}
int br_confronta_n1(void *bb) {
    Banco *b = (Banco *)bb;
    try {
        b->confronta_stato(true);
        b->confronta_dma();
        return 0;
    } catch (Errore &e) {
        b->errore = e.testo;
    }
    return 2;
}
const char *br_errore(void *b) { return ((Banco *)b)->errore.c_str(); }
long br_cicli_rtl(void *b) { return ((Banco *)b)->cicli_rtl; }
long br_letture_n1(void *b) { return ((Banco *)b)->letture_n1; }
long long br_leggi(void *b, int f, unsigned a) {
    try { return (long long)((Banco *)b)->leggi(f, a); } catch (Errore &) { return -1; }
}
int br_scrivi(void *b, int f, unsigned a, unsigned long long d) {
    try { ((Banco *)b)->scrivi(f, a, d); return 0; } catch (Errore &) { return 1; }
}

// per le prove dirette (test_cl.py): cicli senza accessi, stato della shell finta, cicli fatti dalla preparazione
void br_tick(void *bb, int f, long n) { for (long i = 0; i < n; i++) ((Banco *)bb)->tick(f); }
void br_finta(long *out) {
    finta_stat s = finta_statistiche();
    out[0] = s.transazioni; out[1] = s.max_cicli; out[2] = s.oltre_8us; out[3] = s.errori_protocollo;
}
const char *br_finta_errore() { return finta_errore(); }
void br_finta_azzera() { finta_azzera_errore(); }
void br_finta_opzioni(unsigned long long seme, int spezza) { finta_opzioni(seme, spezza); }
long br_durata(void *bb, int f, int quale) { Banco *b = (Banco *)bb; return quale ? b->corsa[f] : b->prep[f]; }
void br_azzera_durata(void *bb, int f) { Banco *b = (Banco *)bb; b->prep[f] = 0; b->corsa[f] = 0; }
// reset della CL f (rst_n basso per n cicli)
void br_reset(void *bb, int f, int n) {
    Banco *b = (Banco *)bb;
    b->fpga[f]->rst_n = 0;
    for (int i = 0; i < n; i++) b->tick(f);
    b->fpga[f]->rst_n = 1;
    b->tick(f);
}
void br_forza(int size, int burst) { finta_forza(size, burst); }
void br_limite(long n) { finta_limite(n); }
void br_perdi_bar4(int n) { finta_perdi_bar4(n); }
int br_canali(int caso, long d, unsigned long long a, unsigned long long b, const uint64_t *dati, uint64_t *letti,
              long *info) { return finta_canali(caso, d, a, b, dati, letti, info); }
void br_durante(const uint32_t *op, int n) { finta_durante(op, n); }
int br_durante_ris(uint32_t *out, int max) { return finta_durante_ris(out, max); }
long br_cicli_f(int f) { return finta_cicli(f); }

}  // extern "C"
