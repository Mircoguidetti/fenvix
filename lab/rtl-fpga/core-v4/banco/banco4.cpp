// Banco di prova del core v4 (docs/rtl-fpga/core-v4/PROGETTO-core-v4.md §3).
//
// Una libreria con dentro il modello C++ (motore4.cpp, incluso) e F macchine RTL simulate da Verilator, legate da un
// trasporto finto con ritardi a caso, e l'host. Python fa prima la corsa sul modello (che tiene ogni effetto di ogni
// Vcycle), poi chiede qui la stessa corsa. Il banco non dice niente all'RTL di quello che sa dal modello.
//
// A ogni ciclo vero, per ogni FPGA:
//   - se i core emettono (`o_av`), il banco sa quale ciclo logico è e mette in agenda gli effetti che il modello gli dà,
//     ognuno al ciclo vero in cui deve arrivare (emissione + latenza - 1, anche durante una pausa);
//   - i segnali veri di scrittura di tutti i core devono essere esattamente quelli in agenda per questo ciclo;
//   - una pausa dura almeno max(1, hmax) cicli, il registro degli errori è 0.
// Ogni lotto che esce si confronta parola per parola con il modello; nessun lotto ha mai più di Q copie in viaggio. Alla
// fermata: j, parola della fermata, e tutto lo stato (letto direttamente e, se chiesto, con la porta dell'host).
#include "../modello/motore4.cpp"

#include <random>
#include <sstream>

#include "Vfnx4_macchina.h"
#include "verilated.h"
#include "verilated_syms.h"

#ifndef CFG_LANE
#define CFG_LANE 0
#define CFG_LF 0
#define CFG_SC 0
#endif
#ifndef CFG_ATTESA
#define CFG_ATTESA 0                                        // cycles more that the answer of the host port takes: 5 with HR = 1
#endif
#ifndef CFG_NX
#error "CFG_NX, CFG_NY, CFG_L, CFG_W, CFG_CP vengono dalla compilazione (rtl4.py)"
#endif

namespace {

constexpr int NX_ = CFG_NX, NY_ = CFG_NY, NCO = NX_ * NY_, LC = CFG_L, WC = CFG_W, CPC = CFG_CP;
constexpr int HMAX = NX_ + NY_ - 2;
// the lane (CORSIA-v4.md), core NX * NY: built into the circuit or not (CFG_LANE), whether the program has one or not
constexpr int LFC = CFG_LF, SCC = CFG_SC;
constexpr int PAUSA_MIN = !CFG_LANE ? std::max(1, HMAX) : std::max(std::max(1, HMAX), std::max(LC + HMAX - LFC - SCC, LFC + SCC - LC));
constexpr int GIRO = LC + HMAX + 4 + (CFG_LANE ? SCC : 0);
constexpr int BANCHI = 16;
constexpr uint32_t MACCHINA = 0x80000000u, A_ARRIVI_CREDITO = MACCHINA | 5u << 28;
enum Registri { G_AVVIO = 1, G_STATO = 2, G_ERRORI = 3, G_J = 6, G_N = 7, G_MASCHERA = 8, G_CORSA = 9, G_FERMI = 10, G_PAROLA = 11 };

uint32_t a_core(int c, int sp, int off) { return (uint32_t)c << 20 | (uint32_t)sp << 18 | (uint32_t)off; }

struct Riga { uint16_t w[32]; };
struct Messaggio { uint16_t corsa; uint32_t k; std::vector<Riga> righe; size_t mandate = 0; int64_t quando = 0; };
struct Effetto { int core; char tipo; int chi; uint32_t val; };
struct Viste {
    const uint32_t *cp[4], *cn[4];
    const uint16_t *mem, *cas;
    const typename std::conditional<(2 * CFG_XF > 256), uint16_t, uint8_t>::type *x_w, *x_r;       // puntatori della coda, un bit più di XF
    int in_coda() const { return (*x_w - *x_r) & (2 * CFG_XF - 1); }
};
struct VistaCorsia {                                        // the banks of the lane, its writes and its queue
    const uint32_t *m[BANCHI][4];
    const uint16_t *we; const uint8_t *wa; const uint32_t *wd;
    const uint8_t *x_we; const uint16_t *x_val;
};
struct Comando { int f; int64_t quando; bool scrive; uint32_t a; uint64_t d; bool fatto = false; uint64_t letto = 0; };

static bool senza_mem(int c) {                              // CFG_SENZA_MEM: maschera in cifre esadecimali, un bit per core
    static const std::string cifre = CFG_SENZA_MEM;
    size_t k = (size_t)c / 4;
    return k < cifre.size() && std::stoi(cifre.substr(cifre.size() - 1 - k, 1), nullptr, 16) >> c % 4 & 1;
}

struct Scheda {                                             // una FPGA vista dal banco
    std::unique_ptr<Vfnx4_macchina> t;
    std::vector<Viste> viste;                               // with a lane, the last one is its queue
    VistaCorsia corsia;
    std::deque<int> risposte;                               // requests of the host without an answer yet: the command, or -1
    const uint8_t *pronto_v = nullptr, *pronto_l = nullptr, *ferm_v = nullptr;
    int fermata = -1;                                       // numero globale del suo lotto di fermata
    // emissione
    bool avviata = false, partita = false, emesso = false;  // the start was asked; the engine has been seen running
    int64_t avvio = -1, ultimo_av = 0;
    uint32_t jj = 0;
    int tt = 0;
    size_t ip = 0;
    std::vector<std::vector<Effetto>> giro;
    // porte
    std::vector<Riga> tx;                                   // righe del lotto che sta uscendo
    std::deque<std::pair<int64_t, int>> crediti;            // (quando, numero locale) che tornano a questa FPGA
    std::vector<int> arrivi, partenze;                      // numero locale -> globale
    bool rx = false;
    std::map<int, int64_t> resi;                            // per lotto in partenza: crediti tornati
    int64_t scritto[3] = {-1, -1, -1};                      // N, maschera e ingressi fermi come sono nella macchina
};

struct Banco {
    Modello *m;
    VerilatedContext ctx;
    std::vector<Scheda> s;
    std::mt19937_64 rnd;
    int64_t n = 0;                                          // cicli veri, uguali per tutte le FPGA
    // regole del trasporto finto
    int rit_min = 1, rit_max = 1, sfalsa = 0;
    double p_tx = 1, p_cr = 1;                              // probabilità che la porta sia pronta
    std::vector<std::deque<Messaggio>> coda;                // per lotto globale
    std::vector<int> viaggio;                               // copie partite di cui non è tornato il credito a chi manda
    std::deque<std::pair<int64_t, int>> crediti_host;       // (quando, lotto globale)
    std::vector<std::vector<int64_t>> pieno_da;             // per lotto e k mod 8: ciclo vero dell'arrivo del suo ultimo XSEND
    std::vector<Comando> comandi;
    // corsa
    uint16_t corsa_n = 0;
    std::map<uint32_t, int> uscite_avute;                   // Vcycle -> lotti di uscita ricevuti in questa corsa
    std::map<uint32_t, int> parole;
    int n_uscite = 0;
    std::vector<int> lotti_ingresso, lotti_uscita;
    // conti
    int64_t c_effetti = 0, c_pause = 0, c_cicli_pausa = 0, c_lotti = 0, c_n1 = 0, c_vcycle = 0, lat_max = 0;
    int64_t c_pausa_max = 0;
    int pieno_max = 0;                                      // valori in una coda degli XSEND, il massimo visto
    std::string errore;

    int caso(int a, int b) { return a >= b ? a : a + (int)(rnd() % (uint64_t)(b - a + 1)); }
    bool capita(double p) { return p >= 1 || (rnd() >> 11) * 0x1.0p-53 < p; }

    template <class T> const T *dati(int f, const std::string &dove, const char *var) {
        std::string nome = "f" + std::to_string(f) + ".fnx4_macchina." + dove;
        const VerilatedScope *q = ctx.scopeFind(nome.c_str());
        VerilatedVar *v = q ? q->varFind(var) : nullptr;
        if (!v) throw Errore{"banco: " + nome + "." + var + " non trovato"};
        return (const T *)v->datap();
    }

    Banco(Modello *mm, uint64_t seme) : m(mm), rnd(seme) {
        ctx.randReset(2);                                   // registri e memorie accesi a caso: un reset che manca si vede
        ctx.randSeed((int)(seme % 0x7FFFFFFF) + 1);
        if (m->NX != NX_ || m->NY != NY_ || m->L != LC || m->W != WC || m->CP != CPC
            || (m->Lf && (!CFG_LANE || m->Lf != LFC || m->Sc != SCC)))
            throw Errore{"banco: programma con misure diverse dal core costruito"};
        s.resize(m->F);
        size_t nl = m->lotti.size();
        coda.resize(nl); viaggio.assign(nl, 0); pieno_da.assign(nl, std::vector<int64_t>(8, 0));
        for (size_t i = 0; i < nl; i++) {
            auto &x = m->lotti[i];
            auto metti = [&](std::vector<int> &v, int loc) { if ((int)v.size() <= loc) v.resize(loc + 1, -1); v[loc] = (int)i; };
            if (x.a >= 0) metti(s[x.a].arrivi, x.loc_a);
            if (x.da >= 0) metti(s[x.da].partenze, x.loc_da);
            if (x.tipo == INGRESSO) lotti_ingresso.push_back((int)i);
            if (x.tipo == USCITA) lotti_uscita.push_back((int)i);
        }
        n_uscite = (int)lotti_uscita.size();
        for (int f = 0; f < m->F; f++) {
            Scheda &x = s[f];
            x.t.reset(new Vfnx4_macchina(&ctx, ("f" + std::to_string(f)).c_str()));
            x.giro.resize(GIRO);
            for (int c = 0; c < NCO; c++) {
                std::string co = "g_core[" + std::to_string(c) + "].u_core";
                Viste v;
                for (int j = 0; j < 4; j++) {
                    v.cp[j] = dati<uint32_t>(f, co + ".u_rf.cp" + std::to_string(j), "m");
                    v.cn[j] = dati<uint32_t>(f, co + ".u_rf.cn" + std::to_string(j), "m");
                }
                v.mem = dati<uint16_t>(f, co, "mem");
                v.cas = dati<uint16_t>(f, co, "cas");
                v.x_w = dati<std::remove_cv_t<std::remove_pointer_t<decltype(v.x_w)>>>(f, co, "x_w");
                v.x_r = dati<std::remove_cv_t<std::remove_pointer_t<decltype(v.x_r)>>>(f, co, "x_r");
                x.viste.push_back(v);
            }
            if (CFG_LANE) {
                const std::string co = "g_lane.u_lane";
                Viste v{};
                v.x_w = dati<std::remove_cv_t<std::remove_pointer_t<decltype(v.x_w)>>>(f, co, "x_w");
                v.x_r = dati<std::remove_cv_t<std::remove_pointer_t<decltype(v.x_r)>>>(f, co, "x_r");
                x.viste.push_back(v);
                for (int b = 0; b < BANCHI; b++) for (int k = 0; k < 4; k++)
                    x.corsia.m[b][k] = dati<uint32_t>(f, co + ".g_bank[" + std::to_string(b) + "].g_copy[" + std::to_string(k) + "]", "m");
                x.corsia.we = dati<uint16_t>(f, co, "t_we"); x.corsia.wa = dati<uint8_t>(f, co, "t_wa"); x.corsia.wd = dati<uint32_t>(f, co, "t_wd");
                x.corsia.x_we = dati<uint8_t>(f, co, "x_we"); x.corsia.x_val = dati<uint16_t>(f, co, "x_val");
            }
            x.pronto_v = dati<uint8_t>(f, "u_consegna", "pronto_v");
            x.pronto_l = dati<uint8_t>(f, "u_consegna", "pronto_l");
            x.ferm_v = dati<uint8_t>(f, "u_consegna", "ferm_v");
            for (int i : x.arrivi) if (i >= 0 && m->lotti[i].tipo == FERMATA) x.fermata = i;
            x.t->rst = 1; batti(f); batti(f); x.t->rst = 0;
        }
    }

    // ------------------------------------------------------------------ porta dell'host, a motore fermo
    // the answer comes after the edge of the request, or some cycles later when the port has registers (HR = 1): always in order
    void batti(int f) { auto &t = *s[f].t; t.clk = 0; t.eval(); t.clk = 1; t.eval(); risposta(f); }
    void risposta(int f) {
        Scheda &x = s[f];
        if (!x.t->h_ack) return;
        if (x.risposte.empty()) { if (x.t->rst) return; throw Errore{"porta dell'host: una risposta che nessuno ha chiesto"}; }
        if (x.risposte.front() >= 0) comandi[x.risposte.front()].letto = x.t->h_rd;
        x.risposte.pop_front();
    }
    void aspetta(int f, const char *che) {
        s[f].t->h_req = s[f].t->h_we = 0;                       // the last cycle of a run may have left a command there
        for (int i = 0; !s[f].risposte.empty(); i++) {
            if (i == CFG_ATTESA) throw Errore{std::string("porta dell'host: manca la risposta a una ") + che};
            batti(f);
        }
    }
    void scrivi(int f, uint32_t a, uint64_t d) {
        auto &t = *s[f].t;
        quiete(t);
        t.h_req = 1; t.h_we = 1; t.h_addr = a; t.h_wd = d;
        s[f].risposte.push_back(-1);
        batti(f);
        t.h_req = 0; t.h_we = 0;
        if (s[f].risposte.size() > CFG_ATTESA) throw Errore{"porta dell'host: manca la risposta a una scrittura"};
    }
    uint64_t leggi(int f, uint32_t a) {
        auto &t = *s[f].t;
        quiete(t);
        aspetta(f, "scrittura");
        t.h_req = 1; t.h_we = 0; t.h_addr = a;
        s[f].risposte.push_back(-1);
        batti(f);
        t.h_req = 0;
        aspetta(f, "lettura");
        return t.h_rd;
    }
    static void quiete(Vfnx4_macchina &t) { t.rx_v = 0; t.cred_v = 0; t.tx_pronto = 0; t.cr_pronto = 0; }

    // ------------------------------------------------------------------ segnali larghi di Verilator
    template <class T> static uint32_t bit(const T &x, int k) {
        if constexpr (std::is_integral<T>::value) return (uint32_t)(x >> k) & 1;
        else return (x[k / 32] >> (k % 32)) & 1;
    }
    template <class T> static uint32_t campo(const T &x, int i, int w) {
        uint32_t v = 0;
        for (int b = 0; b < w; b++) v |= bit(x, i * w + b) << b;
        return v;
    }
    template <class T> static int accesi(const T &x) {
        int k = 0;
        for (int i = 0; i < NCO; i++) k += (int)bit(x, i);
        return k;
    }
    std::string qui(int f) const { return "ciclo vero " + std::to_string(n) + ", FPGA " + std::to_string(f) + " (Vcycle " +
                                          std::to_string(s[f].jj) + " ciclo " + std::to_string(s[f].tt) + "): "; }

    const Vcycle &atteso(uint32_t k, int f) {
        uint32_t d = k - m->j_storia;
        if (d >= m->storia.size()) throw Errore{qui(f) + "l'RTL fa il Vcycle " + std::to_string(k) + ", che il modello non ha fatto"};
        return m->storia[d];
    }

    // ------------------------------------------------------------------ un ciclo: quello che i core fanno davvero
    void guarda(int f) {
        Scheda &x = s[f];
        auto &t = *x.t;
        if (t.o_av) {
            if (x.emesso) {
                int64_t buco = n - x.ultimo_av - 1;
                if (buco) {
                    c_pause++; c_cicli_pausa += buco; c_pausa_max = std::max(c_pausa_max, buco);
                    if (buco < PAUSA_MIN) throw Errore{qui(f) + "pausa di " + std::to_string(buco) + " cicli, il minimo è " + std::to_string(PAUSA_MIN)};
                }
            }
            x.emesso = true; x.ultimo_av = n;
            if ((bool)t.o_fine != (x.tt == m->vcpl - 1)) throw Errore{qui(f) + "segnale di fine periodo al ciclo sbagliato"};
            auto &ist = m->f[f].ist;
            const Atteso &e = atteso(x.jj, f).fpga[f];
            for (; x.ip < ist.size() && ist[x.ip].t == x.tt; x.ip++) {
                const Istruzione &y = ist[x.ip];
                if (!e.scrive[x.ip]) continue;
                char tipo = y.op == XSEND ? y.core == NCO ? 'y' : 'x' : y.dove == NCO ? 'b' : y.op == SEND ? 'n' : y.op == LST ? 'm' : 'p';      // b, y: lane
                x.giro[(n + y.lat - 1) % GIRO].push_back({y.dove, tipo, tipo == 'n' ? e.chi[x.ip] - RETE : e.chi[x.ip], e.val[x.ip]});
                if (y.op == XSEND) for (auto &z : m->voci_di[f][y.x]) pieno_da[z.first][x.jj & 7] = n + LC;
            }
            if (++x.tt == m->vcpl) { x.tt = 0; x.jj++; x.ip = 0; }
        }
        auto &g = x.giro[n % GIRO];
        int na = accesi(t.t_wep) + accesi(t.t_wen) + accesi(t.t_mwe) + accesi(t.t_xwe);
        if (CFG_LANE) na += __builtin_popcount(*x.corsia.we) + *x.corsia.x_we;
        bool bene = na == (int)g.size();
        for (auto &e : g) {
            if (!bene) break;
            switch (e.tipo) {
            case 'p': bene = bit(t.t_wep, e.core) && (int)campo(t.t_wap, e.core, 11) == e.chi && campo(t.t_wdp, e.core, 17) == e.val; break;
            case 'n': bene = bit(t.t_wen, e.core) && (int)campo(t.t_wan, e.core, 8) == e.chi && campo(t.t_wdn, e.core, 17) == e.val; break;
            case 'm': bene = bit(t.t_mwe, e.core) && (int)campo(t.t_mwa, e.core, 15) == e.chi && campo(t.t_mwd, e.core, 16) == e.val; break;
            case 'b': { int b = e.chi >> 8; bene = (*x.corsia.we >> b & 1) && x.corsia.wa[b] == (e.chi & 255) && x.corsia.wd[b] == e.val; break; }
            case 'y': bene = *x.corsia.x_we && *x.corsia.x_val == e.val; break;
            default: bene = bit(t.t_xwe, e.core) && campo(t.t_xval, e.core, 16) == e.val;
            }
        }
        if (!bene) throw Errore{qui(f) + "effetti diversi dal modello:" + differenza(x, g)};
        c_effetti += na;
        g.clear();
        if (t.o_stato > 1) for (auto &v : x.viste) pieno_max = std::max(pieno_max, v.in_coda());   // nella preparazione i puntatori valgono ancora quelli di prima
        if (*x.pronto_v) {
            int i = x.arrivi.at(*x.pronto_l);
            if (m->lotti[i].tipo == STATO) lat_max = std::max(lat_max, n + 1 - prossimo_pronto(i));
        }
        if (*x.ferm_v) lat_max = std::max(lat_max, n + 1 - prossimo_pronto(x.fermata));
        if (t.o_errore && !errori_ammessi) throw Errore{qui(f) + "errore acceso nella macchina"};
    }
    bool errori_ammessi = false;
    // ciclo vero in cui l'ultimo XSEND del lotto che diventa pronto è arrivato nella coda di chi manda
    std::vector<uint32_t> prossimo;
    int64_t prossimo_pronto(int i) { return pieno_da[i][prossimo[i]++ & 7]; }

    std::string differenza(Scheda &s1, const std::vector<Effetto> &g) const {
        auto &t = *s1.t;
        std::ostringstream o;
        auto uno = [&](char ti, int c, uint32_t chi, uint32_t v) { o << " [" << ti << " core " << c << " " << chi << " = " << v << "]"; };
        o << " modello";
        for (auto &e : g) uno(e.tipo, e.core, (uint32_t)e.chi, e.val);
        o << "; RTL";
        for (int c = 0; c < NCO; c++) {
            if (bit(t.t_wep, c)) uno('p', c, campo(t.t_wap, c, 11), campo(t.t_wdp, c, 17));
            if (bit(t.t_wen, c)) uno('n', c, campo(t.t_wan, c, 8), campo(t.t_wdn, c, 17));
            if (bit(t.t_mwe, c)) uno('m', c, campo(t.t_mwa, c, 15), campo(t.t_mwd, c, 16));
            if (bit(t.t_xwe, c)) uno('x', c, 0, campo(t.t_xval, c, 16));
        }
        if (CFG_LANE) {
            for (int b = 0; b < BANCHI; b++) if (*s1.corsia.we >> b & 1) uno('b', NCO, (uint32_t)b << 8 | s1.corsia.wa[b], s1.corsia.wd[b]);
            if (*s1.corsia.x_we) uno('y', NCO, 0, *s1.corsia.x_val);
        }
        return o.str();
    }

    // ------------------------------------------------------------------ trasporto
    void spedisci(int i, Messaggio &&x) {
        if (++viaggio[i] > m->Q) throw Errore{"lotto " + std::to_string(i) + ": più di Q copie in viaggio"};
        x.quando = n + caso(rit_min, rit_max);
        if (!coda[i].empty()) x.quando = std::max(x.quando, coda[i].back().quando);
        coda[i].push_back(std::move(x));
        c_lotti++;
    }
    int globale(const std::vector<int> &v, int loc, const char *che) {
        if (loc >= (int)v.size() || v[loc] < 0) throw Errore{std::string("numero di lotto sconosciuto (") + che + ")"};
        return v[loc];
    }
    // righe di un lotto dalle parole
    static std::vector<Riga> in_righe(const std::vector<uint16_t> &w) {
        std::vector<Riga> r((w.size() + 31) / 32, Riga{});
        for (size_t k = 0; k < w.size(); k++) r[k / 32].w[k % 32] = w[k];
        return r;
    }

    // ingressi della macchina per questo ciclo
    void prepara(int f) {
        Scheda &x = s[f];
        auto &t = *x.t;
        t.h_req = 0; t.h_we = 0;
        if (x.avvio >= 0 && n >= x.avvio) {
            t.h_req = 1; t.h_we = 1; t.h_addr = MACCHINA | G_AVVIO; t.h_wd = corsa_n;
            x.avvio = -1; x.avviata = true;
            x.risposte.push_back(-1);
        } else {
            for (size_t i = 0; i < comandi.size(); i++) {
                Comando &c = comandi[i];
                if (c.f == f && !c.fatto && n >= c.quando) {
                    t.h_req = 1; t.h_we = c.scrive; t.h_addr = c.a; t.h_wd = c.d;
                    c.fatto = true; x.risposte.push_back((int)i);
                    break;
                }
            }
        }
        t.tx_pronto = capita(p_tx);
        t.cr_pronto = capita(p_cr);
        t.cred_v = !x.crediti.empty() && x.crediti.front().first <= n;
        if (t.cred_v) {
            t.cred_lotto = (uint16_t)x.crediti.front().second;
            viaggio[x.partenze[x.crediti.front().second]]--;
            x.resi[x.crediti.front().second]++;
            x.crediti.pop_front();
        }
        // una riga di uno dei lotti arrivati, scelto a caso: le righe di lotti diversi si mescolano
        t.rx_v = 0;
        int quale = -1, visti = 0;
        for (int i : x.arrivi) if (!coda[i].empty() && coda[i].front().quando <= n && caso(1, ++visti) == 1) quale = i;
        if (quale >= 0) {
            Messaggio &y = coda[quale].front();
            t.rx_v = 1; t.rx_lotto = (uint16_t)m->lotti[quale].loc_a; t.rx_corsa = y.corsa; t.rx_k = y.k;
            t.rx_riga = (uint8_t)y.mandate; t.rx_ultima = y.mandate + 1 == y.righe.size();
            memcpy(&t.rx_d[0], y.righe[y.mandate].w, 64);
            if (++y.mandate == y.righe.size()) coda[quale].pop_front();
        } else {
            for (int i = 0; i < 16; i++) t.rx_d[i] = (uint32_t)rnd();      // niente vale quando rx_v = 0
        }
    }

    // uscite della macchina di questo ciclo (prima del fronte)
    void raccogli(int f) {
        Scheda &x = s[f];
        auto &t = *x.t;
        if (t.tx_v && t.tx_pronto) {
            if (t.tx_riga != x.tx.size()) throw Errore{qui(f) + "riga fuori ordine in uscita"};
            Riga r;
            memcpy(r.w, &t.tx_d[0], 64);
            x.tx.push_back(r);
            if (t.tx_ultima) {
                int i = t.tx_a == 255 ? (int)t.tx_lotto : globale(s.at(t.tx_a).arrivi, t.tx_lotto, "uscita");
                Lotto &l = m->lotti.at(i);
                auto &w = atteso(t.tx_k, f).lotti[i];
                if (l.da != f || t.tx_corsa != corsa_n || x.tx.size() != (w.size() + 31) / 32)
                    throw Errore{qui(f) + "lotto " + std::to_string(i) + ": mittente, corsa o righe sbagliate"};
                for (size_t k = 0; k < w.size(); k++)
                    if (x.tx[k / 32].w[k % 32] != w[k])
                        throw Errore{qui(f) + "lotto " + std::to_string(i) + " del Vcycle " + std::to_string(t.tx_k) + ", parola " +
                                     std::to_string(k) + ": RTL " + std::to_string(x.tx[k / 32].w[k % 32]) + ", modello " + std::to_string(w[k])};
                spedisci(i, Messaggio{t.tx_corsa, t.tx_k, std::move(x.tx)});
                x.tx.clear();
            }
        }
        if (t.cr_v && t.cr_pronto) {
            int64_t q = n + caso(rit_min, rit_max);
            if (t.cr_a == 255) {
                crediti_host.emplace_back(q, (int)t.cr_lotto);
            } else {
                auto &v = s.at(t.cr_a).crediti;
                globale(s[t.cr_a].partenze, t.cr_lotto, "credito");
                if (!v.empty()) q = std::max(q, v.back().first);
                v.emplace_back(q, (int)t.cr_lotto);
            }
        }
    }

    // l'host: svuota uscite e parole, manda i gruppi di ingressi
    const uint16_t *gruppi = nullptr;
    long n_gruppi = 0, per_gruppo = 0;
    uint32_t j0 = 0, prossimo_gruppo = 0;
    bool reattivo = false;
    void host() {
        for (size_t i = 0; i < coda.size(); i++) {
            if (m->lotti[i].a >= 0) continue;
            while (!coda[i].empty() && coda[i].front().quando <= n) {
                Messaggio &y = coda[i].front();                 // il contenuto è già stato confrontato all'uscita
                if (y.corsa == corsa_n) {
                    if (m->lotti[i].tipo == FERMATA) parole[y.k] = y.righe[0].w[0];
                    else uscite_avute[y.k]++;
                }
                coda[i].pop_front();
                auto &v = s[m->lotti[i].da].crediti;
                int64_t q = n + caso(rit_min, rit_max);
                if (!v.empty()) q = std::max(q, v.back().first);
                v.emplace_back(q, m->lotti[i].loc_da);
            }
        }
        for (size_t k = 0; k < crediti_host.size();) {
            if (crediti_host[k].first <= n) { viaggio.at(crediti_host[k].second)--; crediti_host.erase(crediti_host.begin() + (long)k); }
            else k++;
        }
        if (!gruppi || (long)(prossimo_gruppo - j0) >= n_gruppi) return;
        for (int i : lotti_ingresso) if (viaggio[i] >= m->Q) return;
        if (reattivo && prossimo_gruppo != j0 && n_uscite && uscite_avute[prossimo_gruppo - 1] < n_uscite) return;
        const uint16_t *w = gruppi + (long)(prossimo_gruppo - j0) * per_gruppo;
        for (int i : lotti_ingresso) {
            size_t q = m->lotti[i].voci.size();
            spedisci(i, Messaggio{corsa_n, prossimo_gruppo, in_righe(std::vector<uint16_t>(w, w + q))});
            w += q;
        }
        prossimo_gruppo++;
    }

    void ciclo() {
        host();
        for (int f = 0; f < m->F; f++) {
            auto &t = *s[f].t;
            prepara(f);
            t.clk = 0; t.eval();
            guarda(f);
            raccogli(f);
            t.clk = 1; t.eval();
            risposta(f);
            if (s[f].avviata && t.o_stato) { s[f].partita = true; s[f].avviata = false; }
        }
        n++;
    }

    // ------------------------------------------------------------------ corsa: il modello l'ha già fatta (storia)
    void corsa(uint32_t N, uint32_t maschera, int modo, const uint16_t *g, long ng, long pg, uint32_t numero, int64_t limite) {
        j0 = m->j_storia;
        corsa_n = (uint16_t)numero;
        gruppi = modo ? g : nullptr; n_gruppi = ng; per_gruppo = pg; prossimo_gruppo = j0; reattivo = modo == 2;
        uscite_avute.clear(); parole.clear();
        prossimo.assign(m->lotti.size(), j0);
        for (int f = 0; f < m->F; f++) {
            Scheda &x = s[f];
            // solo i registri che cambiano: una corsa può ripartire al ciclo dopo che la FPGA si è fermata
            const uint64_t v[3] = {N, maschera, modo == 0};
            const uint32_t reg[3] = {G_N, G_MASCHERA, G_FERMI};
            for (int i = 0; i < 3; i++) if (x.scritto[i] != (int64_t)v[i]) { scrivi(f, MACCHINA | reg[i], v[i]); x.scritto[i] = (int64_t)v[i]; }
            aspetta(f, "scrittura");
            x.avvio = n + caso(0, sfalsa); x.avviata = x.partita = x.emesso = false;
            x.jj = j0; x.tt = 0; x.ip = 0;
        }
        int64_t fermo_da = 0;
        auto avanti = [&](const char *che) {
            int64_t e = c_effetti;
            ciclo();
            bool viva = c_effetti != e;
            for (auto &x : s) viva |= x.t->o_av != 0;
            fermo_da = viva ? 0 : fermo_da + 1;
            if (fermo_da > limite) {
                std::string d;
                for (int f = 0; f < m->F; f++) d += " " + qui(f) + "stato " + std::to_string(s[f].t->o_stato);
                throw Errore{std::string("macchina bloccata, ") + che + ":" + d};
            }
        };
        auto ferme = [&] { for (auto &x : s) if (!x.partita || x.t->o_stato != 0) return false; return true; };
        while (!ferme()) {
            std::vector<bool> girava;
            for (auto &x : s) girava.push_back(x.t->o_stato != 0);
            avanti("in corsa");
            for (int f = 0; f < m->F; f++)                      // ferma vuol dire anche: tutti gli XSEND già presi dalla raccolta
                if (girava[f] && !s[f].t->o_stato)
                    for (auto &v : s[f].viste) if (v.in_coda()) throw Errore{qui(f) + "ferma con valori ancora nelle code degli XSEND"};
        }
        uint32_t fine = m->j;
        fermo_da = 0;
        // ferma vuol dire che ogni lotto dei Vcycle fatti è già partito: il conto del credito lo dice subito (ISA §5.6)
        if (n % 2) for (int f = 0; f < m->F; f++)
            for (size_t l = 0; l < s[f].partenze.size(); l++) {
                int64_t vero = c_vcycle + (int64_t)(fine - j0) - s[f].resi[(int)l], letto = (int64_t)leggi(f, A_ARRIVI_CREDITO | (uint32_t)l << 1);
                if (letto != vero) throw Errore{qui(f) + "appena ferma il lotto in partenza " + std::to_string(l) + " ha " + std::to_string(letto) + " copie in viaggio, non " + std::to_string(vero)};
            }
        auto tutte = [&] {                                      // ISA §5.6: l'host aspetta uscite e parole fino a j - 1
            for (uint32_t k = j0; k != fine; k++) {
                auto u = uscite_avute.find(k);
                if (n_uscite && (u == uscite_avute.end() || u->second < n_uscite)) return false;
                if (m->ferma && !parole.count(k)) return false;
            }
            return true;
        };
        while (!tutte()) avanti("ferma, uscite che non arrivano");
        for (int f = 0; f < m->F; f++) {
            if (s[f].t->o_j != fine || s[f].jj != fine || s[f].tt)
                throw Errore{qui(f) + "si è fermata con j = " + std::to_string(s[f].t->o_j) + ", il modello con " + std::to_string(fine)};
            // (metà delle volte: ogni lettura è un ciclo in più prima della corsa dopo)
            for (auto &g2 : s[f].giro) if (!g2.empty()) throw Errore{qui(f) + "effetti che non sono mai arrivati"};
            if (m->ferma && n % 2 && (int)leggi(f, MACCHINA | G_PAROLA) != m->storia.back().parola)
                throw Errore{qui(f) + "parola della fermata sbagliata nel registro"};
        }
        if (uscite_avute.size() > (size_t)(fine - j0)) throw Errore{"uscite di Vcycle in più"};
        gruppi = nullptr;
        c_vcycle += fine - j0;
        confronta(false);
    }

    // il solo RTL parte per una corsa lunga, senza trasporto, e dopo `cicli` cicli arriva un reset
    void azzera(int64_t cicli) {
        for (int f = 0; f < m->F; f++) {
            scrivi(f, MACCHINA | G_N, 1000);
            scrivi(f, MACCHINA | G_AVVIO, (uint16_t)(corsa_n + 1));
            for (int64_t i = 0; i < cicli; i++) batti(f);
            s[f].t->rst = 1; batti(f); batti(f); s[f].t->rst = 0; s[f].risposte.clear();
            for (auto &x : s[f].scritto) x = -1;
        }
    }
    void passa(int64_t cicli) { for (int64_t i = 0; i < cicli; i++) ciclo(); }

    // il trasporto si vuota e i crediti tornano: il conto che l'host legge è 0 per ogni lotto (ISA §5.6)
    void svuota() {
        for (int64_t i = 0; i < 100000; i++) {
            bool vuoto = true;
            for (int v : viaggio) vuoto &= v == 0;
            if (vuoto) {
                passa(4);
                for (int f = 0; f < m->F; f++)
                    for (size_t l = 0; l < s[f].partenze.size(); l++)
                        if (leggi(f, A_ARRIVI_CREDITO | (uint32_t)l << 1)) throw Errore{"conto del credito diverso da 0 a trasporto vuoto"};
                return;
            }
            ciclo();
        }
        throw Errore{"il trasporto non si vuota: crediti che non tornano"};
    }

    // ------------------------------------------------------------------ stato intero a motore fermo
    void confronta(bool n1) {
        for (int f = 0; f < m->F; f++) {
            Fpga &x = m->f[f];
            for (int c = 0; c < NCO; c++) {
                const Viste &v = s[f].viste[c];
                auto dove = [&](const char *che, int i) { return "FPGA " + std::to_string(f) + " core " + std::to_string(c) + " " + che + " " + std::to_string(i); };
                for (int r = 0; r < R; r++) {
                    const uint32_t *const *q = r < RETE ? v.cp : v.cn;
                    int a = r < RETE ? r : r - RETE;
                    uint32_t w = (uint32_t)x.C[c][r] << 16 | x.V[c][r];
                    for (int j = 0; j < 4; j++)
                        if ((q[j][a] & 0x1FFFF) != w)
                            throw Errore{"stato diverso, " + dove("registro", r) + ": RTL " + std::to_string(q[j][a] & 0x1FFFF) + ", modello " + std::to_string(w)};
                    if (n1 && leggi(f, a_core(c, 0, r)) != w) throw Errore{"porta dell'host: " + dove("registro", r)};
                }
                for (int a = 0; a < (senza_mem(c) ? 0 : WC); a++) {
                    if (v.mem[a] != x.M[c][a]) throw Errore{"stato diverso, " + dove("memoria", a)};
                    if (n1 && leggi(f, a_core(c, 1, a)) != x.M[c][a]) throw Errore{"porta dell'host: " + dove("memoria", a)};
                }
                if (n1) for (int a = 0; a < 2 * CPC; a++)
                    if (leggi(f, a_core(c, 3, 8192 + a)) != v.cas[a]) throw Errore{"porta dell'host: " + dove("cassetta", a)};
            }
            if (m->Lf) for (int r = 0; r < RC; r++) {               // the lane, all four copies of every bank
                uint32_t w = (uint32_t)x.C[NCO][r] << 16 | x.V[NCO][r];
                for (int k = 0; k < 4; k++)
                    if (s[f].corsia.m[r >> 8][k][r & 255] != w)
                        throw Errore{"stato diverso, FPGA " + std::to_string(f) + " corsia registro " + std::to_string(r) + " copia " + std::to_string(k) + ": RTL " +
                                     std::to_string(s[f].corsia.m[r >> 8][k][r & 255]) + ", modello " + std::to_string(w)};
                if (n1 && leggi(f, a_core(NCO, 0, r)) != w) throw Errore{"porta dell'host: FPGA " + std::to_string(f) + " corsia registro " + std::to_string(r)};
            }
            // cassetta: contano i posti di S(j), nella copia di j (ISA §6.2)
            for (auto &l : m->lotti)
                if (l.a == f && l.tipo == STATO)
                    for (auto &z : l.voci)
                        for (auto &q : z.posti) {
                            int a = 2 * q.second + (int)(m->j & 1);
                            if (s[f].viste[q.first].cas[a] != x.K[q.first][a])
                                throw Errore{"stato diverso, FPGA " + std::to_string(f) + " core " + std::to_string(q.first) + " cassetta " + std::to_string(a)};
                        }
        }
        if (n1) c_n1++;
    }
};

thread_local std::string errore_banco;
template <class G> int prova(void *bb, G g) {
    Banco *b = (Banco *)bb;
    try { g(*b); return 0; }
    catch (Errore &e) { b->errore = e.testo; }
    catch (std::exception &e) { b->errore = std::string("banco: ") + e.what(); }
    return 1;
}

}  // namespace

extern "C" {

void *b4_nuovo(void *modello, uint64_t seme) {
    try { return new Banco((Modello *)modello, seme); }
    catch (Errore &e) { errore_banco = e.testo; }
    catch (std::exception &e) { errore_banco = std::string("banco: ") + e.what(); }
    return nullptr;
}
const char *b4_errore_nuovo() { return errore_banco.c_str(); }
const char *b4_errore(void *b) { return ((Banco *)b)->errore.c_str(); }
void b4_libera(void *b) { delete (Banco *)b; }
void b4_trasporto(void *bb, int rmin, int rmax, int sfalsa, double p_tx, double p_cr) {
    Banco *b = (Banco *)bb;
    b->rit_min = rmin; b->rit_max = rmax; b->sfalsa = sfalsa; b->p_tx = p_tx; b->p_cr = p_cr;
}
int b4_scritture(void *b, int f, const uint32_t *a, const uint64_t *d, long n) {
    return prova(b, [&](Banco &x) { for (long i = 0; i < n; i++) x.scrivi(f, a[i], d[i]); x.aspetta(f, "scrittura"); });
}
// zero in every word of the local memories without the port: for a machine of 306 cores with 32,768 words the load would be 10 million writes for each FPGA
int b4_memorie_a_zero(void *b) {
    return prova(b, [&](Banco &x) {
        for (auto &f : x.s) for (int c = 0; c < NCO; c++) if (!senza_mem(c)) memset(const_cast<uint16_t *>(f.viste[c].mem), 0, WC * sizeof(uint16_t));
    });
}
int b4_leggi(void *b, int f, uint32_t a, uint64_t *d) { return prova(b, [&](Banco &x) { *d = x.leggi(f, a); }); }
int b4_corsa(void *b, uint32_t N, uint32_t maschera, int modo, const uint16_t *g, long ng, long pg, uint32_t numero, int64_t limite) {
    return prova(b, [&](Banco &x) { x.corsa(N, maschera, modo, g, ng, pg, numero, limite); });
}
int b4_passa(void *b, int64_t cicli) { return prova(b, [&](Banco &x) { x.passa(cicli); }); }
int b4_azzera(void *b, int64_t cicli) { return prova(b, [&](Banco &x) { x.azzera(cicli); }); }
int b4_svuota(void *b) { return prova(b, [&](Banco &x) { x.svuota(); }); }
int b4_confronta(void *b, int n1) { return prova(b, [&](Banco &x) { x.confronta(n1 != 0); }); }
// un comando dell'host a un ciclo vero dato, dentro la prossima corsa; b4_comando_letto dopo la corsa
int b4_comando(void *bb, int f, int64_t fra, int scrive, uint32_t a, uint64_t d) {
    Banco *b = (Banco *)bb;
    b->comandi.push_back({f, b->n + fra, scrive != 0, a, d});
    return (int)b->comandi.size() - 1;
}
uint64_t b4_comando_letto(void *b, int i, int *fatto) { auto &c = ((Banco *)b)->comandi.at(i); *fatto = c.fatto; return c.letto; }
// una corsa del solo RTL (F = 1), senza modello né trasporto: per le prove dei segnali di errore
int b4_solo_rtl(void *b, uint32_t N, int64_t limite) {
    return prova(b, [&](Banco &x) {
        x.scrivi(0, MACCHINA | G_N, N);
        x.scrivi(0, MACCHINA | G_MASCHERA, 0);
        x.scrivi(0, MACCHINA | G_FERMI, 1);
        x.scrivi(0, MACCHINA | G_AVVIO, 1);
        x.aspetta(0, "scrittura");
        for (int64_t i = 0; x.s[0].t->o_stato != 0; i++) {
            x.batti(0);
            if (i > limite) throw Errore{"la corsa del solo RTL non finisce"};
        }
    });
}
int b4_riempimento(void *b) { return ((Banco *)b)->pieno_max; }
void b4_errori_ammessi(void *b, int si) { ((Banco *)b)->errori_ammessi = si != 0; }
// 0 cicli veri, 1 effetti confrontati, 2 pause, 3 cicli di pausa, 4 lotti, 5 letture intere con la porta, 6 Vcycle,
// 7 scambio più lungo (ultimo XSEND nella coda -> lotto pronto), 8 pausa più lunga
int64_t b4_conto(void *bb, int i) {
    Banco *b = (Banco *)bb;
    const int64_t v[] = {b->n, b->c_effetti, b->c_pause, b->c_cicli_pausa, b->c_lotti, b->c_n1, b->c_vcycle, b->lat_max, b->c_pausa_max};
    return v[i];
}

}  // extern "C"
