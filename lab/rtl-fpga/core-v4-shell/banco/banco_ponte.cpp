// Il ponte fnx4_cl.sv con macchina_finta.sv: letture e scritture PCIS, accessi OCL e reset a caso, tutto insieme.
// Uso: Vfnx_cl SEME CICLI     rc 1 e una riga ERRORE al primo sbaglio
// Controlla: ogni battuta letta (dati, rid, rlast, rvalid e dati fermi senza rready), mai due transazioni prese insieme, ogni parola
// scritta (indirizzo, dato, ordine; niente di più), ogni risposta OCL, niente dopo un reset. Niente bloccato: se la shell è pronta, dopo 400
// cicli qualcosa deve essere andato avanti, e un accesso OCL finisce in 60. Una lettura con la shell sempre
// pronta e senza OCL non supera 35 cicli ogni 4 battute, più 14.
#include "Vfnx_cl.h"
#include "verilated.h"
#include <cstdarg>
#include <cstdio>
#include <cstdlib>
#include <deque>
#include <random>
using U = unsigned long long;
using W32 = unsigned;

static long t = 0;
static int errore(const char *f, ...) {
    va_list a;
    va_start(a, f);
    printf("ERRORE al ciclo %ld: ", t);
    vprintf(f, a);
    puts("");
    return 1;
}
struct Transazione { U a; int len, id; bool cattiva, scrive; };
struct Parola { W32 a; U d; };

int main(int argc, char **argv) {
    if (argc != 3) return 2;
    std::mt19937_64 g(strtoull(argv[1], nullptr, 10));
    const long cicli = atol(argv[2]);
    auto r = [&](int n) { return int(g() % unsigned(n)); };
    Verilated::randReset(2);
    Verilated::randSeed(atoi(argv[1]) + 1);
    Vfnx_cl d;
    d.write_ahead = 0;                          // no write waits in front of the bridge: there is no crossing here
    // PCIS: una transazione offerta (indirizzo), una presa
    bool offerta = false, presa = false;
    Transazione o{}, p{};
    int battuta = 0, w_battuta = 0;                       // della lettura; della scrittura, prossima da dare
    bool w_offerta = false, w_finita = false, fermo = false, comoda = false;
    U corsie[8] = {}, prima[8] = {};
    W32 strobe_lo = 0, strobe_hi = 0;
    long t_presa = 0, t_pcis = 0, t_ocl = 0;              // cicli in cui la shell era pronta e il ponte non ha fatto niente: PCIS, OCL
    std::deque<Parola> attese;                            // parole del PCIS che devono arrivare alla macchina
    // OCL: una scrittura o una lettura indiretta, a passi
    int passo = 0, rst = 5;
    bool aw = false, w = false, ar = false, mandato = false;
    W32 oa = 0;
    U od = 0;
    bool o_scrive = false, o_attesa = false;              // il comando è partito, la richiesta alla macchina non si è ancora vista
    int pr = 50, po = 30;
    long letture = 0, scritture = 0, battute = 0, ocl = 0, reset = 0;
    static const W32 REG_W[4] = {0x10, 0x14, 0x18, 0x1C};
    d.clk = 0;
    for (t = 0; t < cicli; t++) {
        if (t % 4000 == 0) { pr = r(3) == 0 ? 100 : r(4) == 0 ? 2 : 5 + r(95); po = r(3) == 0 ? 0 : r(100); }
        if (!rst && r(15000) == 0) { rst = 1 + r(3); reset++; }
        d.rst_n = rst == 0;
        if (rst) {
            rst--;
            t_pcis = t_ocl = 0;
            offerta = presa = w_offerta = fermo = aw = w = ar = mandato = o_attesa = false;
            passo = 0;
            attese.clear();
        }
        const bool vivo = d.rst_n;
        if (vivo && !offerta && r(100) < 40) {
            const int q = r(8);
            o = {(g() << 3) & ~63ULL, q == 0 ? 255 : q < 3 ? 63 : q == 3 ? 0 : r(6), r(65536), r(12) == 0, r(3) == 0};
            if (r(10) == 0) o.a = 0x7FFFFFFC0ULL - 64ULL * U(r(4));      // a cavallo della fine della finestra
            offerta = true;
        }
        d.pcis_arvalid = offerta && !o.scrive; d.pcis_araddr = o.a | 0; d.pcis_arlen = o.len; d.pcis_arid = o.id;
        d.pcis_arsize = o.cattiva ? 5 : 6; d.pcis_arburst = 1;
        d.pcis_awvalid = offerta && o.scrive; d.pcis_awaddr = o.a; d.pcis_awlen = o.len; d.pcis_awid = o.id;
        d.pcis_awsize = 6; d.pcis_awburst = o.cattiva ? 0 : 1;
        if (vivo && presa && p.scrive && !w_offerta && !w_finita && r(100) < pr) {
            for (U &c : corsie) c = g();
            strobe_lo = strobe_hi = ~0u;
            if (r(4) == 0) { strobe_lo = r(2) ? 0xFFFF00FFu : 0xFFFFFF0Fu; strobe_hi = 0x00FFFFFFu; }
            w_offerta = true;
        }
        d.pcis_wvalid = w_offerta; d.pcis_wlast = w_battuta == p.len; d.pcis_wstrb = (U(strobe_hi) << 32) | strobe_lo;
        for (int k = 0; k < 8; k++) { d.pcis_wdata[2 * k] = W32(corsie[k]); d.pcis_wdata[2 * k + 1] = W32(corsie[k] >> 32); }
        d.pcis_rready = r(100) < pr; d.pcis_bready = r(100) < pr;
        // OCL: 0 fermo; 1-4 scritture di indirizzo, dato basso, dato alto, comando; 5-6 letture di RLO e RHI
        if (vivo && passo == 0 && r(100) < po) { passo = 1; oa = W32(g()) & ~31u; od = g(); o_scrive = r(2); mandato = false; }
        if (vivo && passo && !mandato) {
            if (passo <= 4) aw = w = true; else ar = true;
            mandato = true;
        }
        d.ocl_awvalid = aw; d.ocl_wvalid = w; d.ocl_arvalid = ar;
        d.ocl_awaddr = passo ? REG_W[(passo - 1) & 3] : 0;
        d.ocl_wdata = passo == 1 ? oa : passo == 2 ? W32(od) : passo == 3 ? W32(od >> 32) : W32(o_scrive);
        d.ocl_araddr = passo == 5 ? 0x20 : 0x24;
        d.ocl_bready = r(4) != 0; d.ocl_rready = r(4) != 0;
        d.clk = 0;
        d.eval();
        if (vivo) {
            // quello che arriva alla macchina
            if (d.o_corre && (d.o_stato & 2)) {
                const U dato = (U(d.t_mwd) << 48) | (U(d.t_xslot) << 32) | (U(d.t_xval) << 16) | (d.t_wdp & 0xFFFF);
                if (o_attesa && o_scrive && d.o_ciclo == oa && dato == od) o_attesa = false;
                else if (!attese.empty() && attese.front().a == d.o_ciclo && attese.front().d == dato) attese.pop_front();
                else return errore("scrittura di %#x mai chiesta, o fuori ordine", d.o_ciclo);
            } else if (d.o_corre && o_attesa && !o_scrive && d.o_ciclo == oa) o_attesa = false;
            // letture
            if (fermo && !d.pcis_rvalid) return errore("rvalid caduto senza rready");
            if (d.pcis_rvalid) {
                if (!presa || p.scrive) return errore("rvalid senza una lettura");
                if (int(d.pcis_rid) != p.id) return errore("rid sbagliato");
                if (d.pcis_rlast != (battuta == p.len)) return errore("rlast alla battuta %d di %d", battuta, p.len);
                for (int k = 0; k < 8; k++) {
                    const U a = p.a / 8 + 8ULL * U(battuta) + U(k), h = (U(d.pcis_rdata[2 * k + 1]) << 32) | d.pcis_rdata[2 * k];
                    const U vuole = p.cattiva || (a >> 32) ? 0 : (U(~W32(a)) << 32) | W32(a);
                    if (h != vuole) return errore("battuta %d corsia %d: %llx, atteso %llx", battuta, k, h, vuole);
                    if (fermo && h != prima[k]) return errore("dati cambiati senza rready");
                    prima[k] = h;
                }
            }
            fermo = d.pcis_rvalid && !d.pcis_rready;
            comoda = comoda && d.pcis_rready && passo == 0;
            if (d.pcis_rvalid && d.pcis_rready) {
                battute++;
                if (battuta++ == p.len) {
                    if (comoda && t - t_presa > 35L * (p.len + 1) / 4 + 14) return errore("lettura di %d battute in %ld cicli", p.len + 1, t - t_presa);
                    presa = false; letture++;
                }
            }
            // scritture
            if (d.pcis_wvalid && d.pcis_wready) {
                for (int k = 0; k < 8; k++) {
                    const U a = p.a / 8 + 8ULL * U(w_battuta) + U(k);
                    if (!p.cattiva && !(a >> 32) && ((d.pcis_wstrb >> (8 * k)) & 0xFF) == 0xFF) attese.push_back({W32(a), corsie[k]});
                }
                w_offerta = false;
                w_finita = w_battuta++ == p.len;
            }
            if (d.pcis_bvalid) {
                if (!presa || !p.scrive || !w_finita || int(d.pcis_bid) != p.id) return errore("bvalid senza una scrittura finita");
                if (!attese.empty()) return errore("scrittura chiusa con %zu parole non arrivate", attese.size());
                if (d.pcis_bready) { presa = false; scritture++; }
            }
            if ((d.pcis_arvalid && d.pcis_arready) || (d.pcis_awvalid && d.pcis_awready)) {
                if (presa) return errore("due transazioni prese insieme");
                p = o; presa = true; offerta = false; battuta = w_battuta = 0; w_finita = false; t_presa = t; comoda = passo == 0;
            }
            const bool avanti = (d.pcis_rvalid && d.pcis_rready) || (d.pcis_wvalid && d.pcis_wready) || (d.pcis_bvalid && d.pcis_bready);
            if (avanti || (!presa && !offerta)) t_pcis = 0;
            else if (!presa) t_pcis++;                    // un indirizzo offerto e non preso
            else if (p.scrive ? (w_finita ? d.pcis_bready : d.pcis_wvalid) : d.pcis_rready) t_pcis++;
            if (t_pcis > 400) return errore("PCIS bloccato");
            if ((d.ocl_bvalid && d.ocl_bready) || (d.ocl_rvalid && d.ocl_rready) || !passo) t_ocl = 0;
            else if (d.ocl_bready && d.ocl_rready && ++t_ocl > 60) return errore("OCL bloccato al passo %d", passo);
            // OCL
            if (aw && d.ocl_awready) { aw = false; if (passo == 4) o_attesa = true; }
            if (w && d.ocl_wready) w = false;
            if (ar && d.ocl_arready) ar = false;
            if (d.ocl_bvalid && d.ocl_bready) {
                if (passo < 1 || passo > 4 || aw || w || (passo == 4 && o_attesa)) return errore("ocl_bvalid al passo %d", passo);
                passo = passo == 4 && o_scrive ? 0 : passo + 1; mandato = false; ocl++;
            }
            if (d.ocl_rvalid && d.ocl_rready) {
                if (passo < 5 || ar) return errore("ocl_rvalid al passo %d", passo);
                if (d.ocl_rdata != (passo == 5 ? oa : ~oa)) return errore("OCL: %#x letto a %#x", d.ocl_rdata, oa);
                passo = passo == 5 ? 6 : 0; mandato = false; ocl++;
            }
        }
        d.clk = 1;
        d.eval();
    }
    if (letture < cicli / 5000 || scritture < cicli / 10000 || ocl < cicli / 1000 || reset < cicli / 60000) return errore("prova troppo vuota: %ld %ld %ld %ld", letture, scritture, ocl, reset);
    printf("%ld letture, %ld battute lette, %ld scritture, %ld accessi OCL, %ld reset\n", letture, battute, scritture, ocl, reset);
}
