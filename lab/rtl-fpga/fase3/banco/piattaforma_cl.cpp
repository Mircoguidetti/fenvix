// Shell finta della fase 3 (P9, docs/rtl-fpga/fase3/P9-shell-F2-piano.md §3.4): le funzioni di
// lab/rtl-fpga/fase3/host/piattaforma.h sopra la CL (fnx_cl.sv) in Verilator, una per FPGA. Due maestri scritti da zero:
//   - OCL, AXI-Lite a 32 bit: indirizzo e dato nello stesso ciclo o in cicli diversi, nei due ordini; wstrb sempre 0xF;
//   - PCIS, AXI4 a 512 bit: XDMA come burst INCR di 4 KB (l'ultimo più corto) che non passano i 4 KB; BAR4 come
//     scritture da 64 byte (o, a scelta, spezzate in pezzi da 4 byte, come può fare la CPU) e letture da 32 bit.
// Tempi come la shell nel caso peggiore (AWS_Shell_Interface_Specification.md r. 237, How_To_Detect_Shell_Timeout.md
// r. 3): a ogni chiamata tutte le sue transazioni sono "inviate" subito (fino a 32 in volo, le altre appena se ne
// chiude una); ognuna deve finire entro 2.000 cicli (8 µs a 250 MHz) dal suo invio. Ritardi a caso con un tetto:
// al più 16 cicli prima di ogni transazione, bready/rready bassi al più 1 ciclo ogni 8 battute.
// Controlli di protocollo: bid/rid uguali all'ID, numero di battute e rlast giusti, nessuna risposta non chiesta.
// Il clock lo fa andare il banco (tick), che a ogni ciclo legge la traccia della macchina.
#include "piattaforma_cl.h"

#include <cstdio>
#include <cstring>
#include <deque>
#include <random>
#include <string>
#include <vector>

#include "Vfnx_cl.h"
#include "piattaforma.h"

namespace {

constexpr long LIMITE = 2000;        // 8 µs a 250 MHz
constexpr long BLOCCATO = 200000;    // un'attesa più lunga di questa è un blocco della CL
constexpr int IN_VOLO = 32;

struct Finta {
    int n = 0, cur = 0;
    Vfnx_cl **m = nullptr;
    void (*tick)(void *, int) = nullptr;
    void *ctx = nullptr;
    std::vector<long> cicli;
    std::mt19937_64 caso{1};
    int bar4_spezza = 0;
    finta_stat st{};
    std::string errore;
    // per le prove dirette: AxSIZE/AxBURST forzati per la prossima transazione PCIS (-1: normali)
    int forza_size = -1, forza_burst = -1;
    // per le prove dirette: operazioni OCL da fare una dopo ogni battuta presa della prossima chiamata PCIS
    // (tipo 0 scrittura, 1 lettura, 2 reset della CL: la transazione si abbandona)
    std::vector<uint32_t> durante;              // terne (tipo, offset, valore)
    std::vector<uint32_t> durante_ris;
    size_t durante_i = 0;
    bool abbandona = false;
    long limite = 0;                            // prove: oltre questo ciclo le chiamate falliscono (0: nessuno)
    int bar4_perdi = 0;                         // prove: tanti pezzi BAR4 dopo si perdono nella shell (mai alla CL)
} F;

Vfnx_cl &M() { return *F.m[F.cur]; }
long ora() { return F.cicli[F.cur]; }
void passo() { F.tick(F.ctx, F.cur); F.cicli[F.cur]++; }
bool oltre_limite() { return F.limite && ora() > F.limite; }
int caso(int n) { return n <= 0 ? 0 : (int)(F.caso() % (unsigned)(n + 1)); }

int sbaglia(const std::string &s) {
    if (F.errore.empty()) F.errore = s;
    F.st.errori_protocollo++;
    return 1;
}

// tempo di una transazione dal suo invio
void chiudi(long inviata) {
    long d = ora() - inviata;
    F.st.transazioni++;
    if (d > F.st.max_cicli) F.st.max_cicli = d;
    if (d > LIMITE) {
        F.st.oltre_8us++;
        if (F.errore.empty())
            F.errore = "transazione finita " + std::to_string(d) + " cicli dopo il suo invio (limite " +
                       std::to_string(LIMITE) + ", 8 µs)";
    }
}

bool risposte_ferme() {
    Vfnx_cl &t = M();
    t.eval();
    if (t.ocl_bvalid || t.ocl_rvalid || t.pcis_bvalid || t.pcis_rvalid) {
        sbaglia("risposta AXI non chiesta");
        return false;
    }
    return true;
}

// ------------------------------------------------------------------ OCL
int ocl_scrivi_grezza(uint32_t a, uint32_t v);
int ocl_leggi_grezza(uint32_t a, uint32_t *v);
int ocl_scrivi(uint32_t a, uint32_t v) {
    if (oltre_limite()) return sbaglia("limite di cicli della prova passato");
    if (!risposte_ferme()) return 1;
    return ocl_scrivi_grezza(a, v);
}
int ocl_leggi(uint32_t a, uint32_t *v) {
    if (oltre_limite()) return sbaglia("limite di cicli della prova passato");
    if (!risposte_ferme()) return 1;
    return ocl_leggi_grezza(a, v);
}
int ocl_scrivi_grezza(uint32_t a, uint32_t v) {
    Vfnx_cl &t = M();
    long inviata = ora();
    int ordine = caso(2), ritardo = caso(3);
    bool aw = false, w = false;
    long k = 0;
    for (int i = 0, k0 = caso(4); i < k0; i++) passo();
    while (!(aw && w)) {
        bool dai_aw = !aw && (ordine != 2 || w || k >= ritardo);
        bool dai_w = !w && (ordine != 1 || aw || k >= ritardo);
        t.ocl_awvalid = dai_aw; t.ocl_awaddr = a;
        t.ocl_wvalid = dai_w; t.ocl_wdata = v; t.ocl_bready = 0; t.ocl_arvalid = 0; t.ocl_rready = 0;
        t.eval();
        // AXI (IHI0022, A3.3.1): la risposta viene dopo l'indirizzo e il dato presi, mai nello stesso ciclo
        if (t.ocl_bvalid) return sbaglia("OCL: bvalid prima dell'indirizzo e del dato presi");
        bool faw = dai_aw && t.ocl_awready, fw = dai_w && t.ocl_wready;
        passo();
        aw |= faw; w |= fw; k++;
        if (k > BLOCCATO) return sbaglia("OCL: indirizzo o dato di una scrittura mai presi");
    }
    t.ocl_awvalid = 0; t.ocl_wvalid = 0;
    int pausa = caso(1);
    for (long j = 0;; j++) {
        t.ocl_bready = j >= pausa;
        t.eval();
        bool fb = t.ocl_bvalid && t.ocl_bready;
        int br = t.ocl_bresp;
        passo();
        if (fb) {
            t.ocl_bready = 0;
            if (br != 0) return sbaglia("OCL: bresp diverso da OKAY");
            break;
        }
        if (j > BLOCCATO) return sbaglia("OCL: risposta a una scrittura mai arrivata");
    }
    chiudi(inviata);
    return 0;
}

int ocl_leggi_grezza(uint32_t a, uint32_t *v) {
    Vfnx_cl &t = M();
    long inviata = ora();
    for (int i = 0, k0 = caso(4); i < k0; i++) passo();
    for (long j = 0;; j++) {
        t.ocl_arvalid = 1; t.ocl_araddr = a; t.ocl_rready = 0; t.ocl_awvalid = 0; t.ocl_wvalid = 0;
        t.eval();
        if (t.ocl_rvalid) return sbaglia("OCL: rvalid prima dell'indirizzo preso");
        bool f = t.ocl_arready;
        passo();
        if (f) break;
        if (j > BLOCCATO) return sbaglia("OCL: indirizzo di una lettura mai preso");
    }
    t.ocl_arvalid = 0;
    int pausa = caso(1);
    for (long j = 0;; j++) {
        t.ocl_rready = j >= pausa;
        t.eval();
        bool fr = t.ocl_rvalid && t.ocl_rready;
        uint32_t d = t.ocl_rdata;
        int rr = t.ocl_rresp;
        passo();
        if (fr) {
            t.ocl_rready = 0;
            if (rr != 0) return sbaglia("OCL: rresp diverso da OKAY");
            *v = d;
            break;
        }
        if (j > BLOCCATO) return sbaglia("OCL: dato di una lettura mai arrivato");
    }
    chiudi(inviata);
    return 0;
}

// ------------------------------------------------------------------ PCIS
int ocl_scrivi(uint32_t a, uint32_t v);
int ocl_leggi(uint32_t a, uint32_t *v);
// una operazione OCL armata con finta_durante; 1 se la transazione va abbandonata (reset della CL)
bool fai_durante() {
    if (F.durante_i * 3 >= F.durante.size()) return false;
    uint32_t tipo = F.durante[F.durante_i * 3], off = F.durante[F.durante_i * 3 + 1], v = F.durante[F.durante_i * 3 + 2];
    F.durante_i++;
    // la transazione PCIS resta a metà: i suoi segnali valid sono bassi (le battute dopo arrivano dopo)
    Vfnx_cl &t = M();
    uint8_t wv = t.pcis_wvalid, rr = t.pcis_rready;
    t.pcis_wvalid = 0; t.pcis_rready = 0;
    uint32_t r = 0;
    int e = 0;
    if (tipo == 0) e = ocl_scrivi_grezza(off, v);
    else if (tipo == 1) e = ocl_leggi_grezza(off, &r);
    else {
        t.rst_n = 0; passo(); passo(); t.rst_n = 1; passo();
        F.abbandona = true;
        t.pcis_awvalid = 0; t.pcis_arvalid = 0; t.pcis_bready = 0;
        return true;
    }
    F.durante_ris.push_back(e ? 0xFFFFFFFFu : r);
    t.pcis_wvalid = wv; t.pcis_rready = rr;
    return false;
}
struct Tr {                  // una transazione AXI4 sul PCIS
    uint64_t ind;            // primo byte
    size_t n;                // byte
    size_t da;               // posizione nel buffer della chiamata
    uint16_t id;
    long inviata = 0;
};

// spezza [ind, ind+n) in transazioni che non passano `grande` byte né un confine di 4 KB
std::vector<Tr> spezza(uint64_t ind, size_t n, size_t grande, uint16_t id) {
    std::vector<Tr> v;
    size_t fatto = 0;
    while (fatto < n) {
        uint64_t a = ind + fatto;
        size_t k = std::min<size_t>({n - fatto, (size_t)(4096 - (a % 4096)), grande});
        v.push_back({a, k, fatto, id});
        fatto += k;
    }
    return v;
}

void metti_bit(VlWide<16> &w, int byte, uint8_t x) {
    uint32_t &p = w[byte / 4];
    int s = (byte % 4) * 8;
    p = (p & ~(0xFFu << s)) | ((uint32_t)x << s);
}
uint8_t prendi_bit(const VlWide<16> &w, int byte) { return (uint8_t)(w[byte / 4] >> ((byte % 4) * 8)); }

int scrivi_tr(const Tr &x, const uint8_t *buf) {
    Vfnx_cl &t = M();
    uint64_t riga0 = x.ind / 64, rigan = (x.ind + x.n - 1) / 64;
    int battute = (int)(rigan - riga0 + 1);
    for (int i = 0, k0 = caso(16); i < k0; i++) passo();
    if (!risposte_ferme()) return 1;
    for (long j = 0;; j++) {
        t.pcis_awvalid = 1; t.pcis_awid = x.id; t.pcis_awaddr = x.ind; t.pcis_awlen = (uint8_t)(battute - 1);
        t.pcis_awsize = F.forza_size >= 0 ? F.forza_size : 6; t.pcis_awburst = F.forza_burst >= 0 ? F.forza_burst : 1;
        t.pcis_wvalid = 0; t.pcis_bready = 0; t.pcis_arvalid = 0;
        t.pcis_rready = 0;
        t.eval();
        if (t.pcis_bvalid) return sbaglia("PCIS: bvalid prima dell'ultima battuta");
        bool f = t.pcis_awready;
        passo();
        if (f) break;
        if (j > BLOCCATO) return sbaglia("PCIS: indirizzo di una scrittura mai preso");
    }
    t.pcis_awvalid = 0;
    for (int b = 0; b < battute; b++) {
        uint64_t riga = riga0 + (uint64_t)b;
        VlWide<16> d;
        for (int i = 0; i < 16; i++) d[i] = (uint32_t)F.caso();       // i byte senza strobe sono a caso
        uint64_t strb = 0;
        for (int k = 0; k < 64; k++) {
            uint64_t a = riga * 64 + (uint64_t)k;
            if (a >= x.ind && a < x.ind + x.n) {
                metti_bit(d, k, buf[x.da + (a - x.ind)]);
                strb |= 1ull << k;
            }
        }
        for (long j = 0;; j++) {
            t.pcis_wvalid = 1; t.pcis_wdata = d; t.pcis_wstrb = strb; t.pcis_wlast = b == battute - 1;
            t.eval();
            if (t.pcis_bvalid) return sbaglia("PCIS: bvalid prima dell'ultima battuta");
            bool f = t.pcis_wready;
            passo();
            if (f) break;
            if (j > BLOCCATO) return sbaglia("PCIS: battuta di una scrittura mai presa");
        }
        t.pcis_wvalid = 0;
        if (fai_durante()) return 4;
    }
    t.pcis_wvalid = 0; t.pcis_wlast = 0;
    int pausa = caso(1);
    for (long j = 0;; j++) {
        t.pcis_bready = j >= pausa;
        t.eval();
        bool fb = t.pcis_bvalid && t.pcis_bready;
        int id = t.pcis_bid, br = t.pcis_bresp;
        passo();
        if (fb) {
            t.pcis_bready = 0;
            if (id != x.id) return sbaglia("PCIS: bid diverso dall'awid");
            if (br != 0) return sbaglia("PCIS: bresp diverso da OKAY");
            break;
        }
        if (j > BLOCCATO) return sbaglia("PCIS: risposta a una scrittura mai arrivata");
    }
    chiudi(x.inviata);
    return 0;
}

int leggi_tr(const Tr &x, uint8_t *buf) {
    Vfnx_cl &t = M();
    uint64_t riga0 = x.ind / 64, rigan = (x.ind + x.n - 1) / 64;
    int battute = (int)(rigan - riga0 + 1);
    for (int i = 0, k0 = caso(16); i < k0; i++) passo();
    if (!risposte_ferme()) return 1;
    for (long j = 0;; j++) {
        t.pcis_arvalid = 1; t.pcis_arid = x.id; t.pcis_araddr = x.ind; t.pcis_arlen = (uint8_t)(battute - 1);
        t.pcis_arsize = F.forza_size >= 0 ? F.forza_size : 6; t.pcis_arburst = F.forza_burst >= 0 ? F.forza_burst : 1;
        t.pcis_awvalid = 0; t.pcis_wvalid = 0; t.pcis_rready = 0;
        t.pcis_bready = 0;
        t.eval();
        if (t.pcis_rvalid) return sbaglia("PCIS: rvalid prima dell'indirizzo preso");
        bool f = t.pcis_arready;
        passo();
        if (f) break;
        if (j > BLOCCATO) return sbaglia("PCIS: indirizzo di una lettura mai preso");
    }
    t.pcis_arvalid = 0;
    for (int b = 0; b < battute; b++) {
        int pausa = (b % 8 == 0) ? caso(1) : 0;
        for (long j = 0;; j++) {
            t.pcis_rready = j >= pausa;
            t.eval();
            bool fr = t.pcis_rvalid && t.pcis_rready;
            int id = t.pcis_rid, rr = t.pcis_rresp, last = t.pcis_rlast;
            VlWide<16> d = t.pcis_rdata;
            passo();
            if (fr) {
                if (id != x.id) return sbaglia("PCIS: rid diverso dall'arid");
                if (rr != 0) return sbaglia("PCIS: rresp diverso da OKAY");
                if (last != (b == battute - 1)) return sbaglia("PCIS: rlast sbagliato");
                uint64_t riga = riga0 + (uint64_t)b;
                for (int k = 0; k < 64; k++) {
                    uint64_t a = riga * 64 + (uint64_t)k;
                    if (a >= x.ind && a < x.ind + x.n) buf[x.da + (a - x.ind)] = prendi_bit(d, k);
                }
                t.pcis_rready = 0;
                if (fai_durante()) return 4;
                break;
            }
            if (j > BLOCCATO) return sbaglia("PCIS: battuta di una lettura mai arrivata");
        }
    }
    t.pcis_rready = 0;
    t.eval();
    if (t.pcis_rvalid) return sbaglia("PCIS: battute in più in una lettura");
    chiudi(x.inviata);
    return 0;
}

// una chiamata: tutte le transazioni inviate subito, al più 32 in volo
int chiamata(std::vector<Tr> v, uint8_t *buf, bool scrive) {
    long t0 = ora();
    int r = 0;
    for (size_t i = 0; i < v.size() && !r; i++) {
        if (i < (size_t)IN_VOLO) v[i].inviata = t0;
        r = scrive ? scrivi_tr(v[i], buf) : leggi_tr(v[i], buf);
        if (i + IN_VOLO < v.size()) v[i + IN_VOLO].inviata = ora();   // se ne chiude una: parte la 33-esima dopo
    }
    F.forza_size = F.forza_burst = -1;
    F.durante.clear(); F.durante_i = 0;
    if (r) return r;
    return F.st.oltre_8us ? 3 : 0;
}

// ------------------------------------------------------------------ prove dei canali (prova_canali di test_cl.py)
// La finta normale manda una transazione alla volta. Qui un maestro che usa i canali AXI come la shell può: dato
// prima dell'indirizzo, AW e AR insieme, una seconda transazione in attesa mentre la prima non è finita (con bready o
// rready bassi a lungo), un `avvio` dall'OCL nello stesso ciclo di un AW. Una battuta per transazione (awlen 0).
struct Op {
    bool scrive; uint64_t ind; uint16_t id; long da;   // da: primo ciclo con AxVALID
    long dato;                                          // scritture: primo ciclo con WVALID (anche prima di AW)
    VlWide<16> d;
    bool a = false, w = false, fatta = false;           // indirizzo preso, dato preso, risposta presa
    long t_a = -1, t_w = -1;
};
int motore(std::vector<Op> &op, long bready_da, long rready_da, long ocl_avvio_da, uint32_t ocl_a, uint64_t *letti,
           long *info) {
    Vfnx_cl &t = M();
    if (!risposte_ferme()) return 1;
    bool o_aw = ocl_avvio_da < 0, o_w = ocl_avvio_da < 0, o_b = ocl_avvio_da < 0;
    size_t nl = 0;
    for (long c = 0;; c++) {
        Op *aw = nullptr, *ar = nullptr, *wd = nullptr;
        for (auto &o : op) if (o.scrive && !o.a) { aw = &o; break; }          // AW in ordine
        for (auto &o : op) if (!o.scrive && !o.a) { ar = &o; break; }
        for (auto &o : op) if (o.scrive && !o.w) { wd = &o; break; }          // W in ordine delle scritture
        if (aw && c < aw->da) aw = nullptr;
        if (ar && c < ar->da) ar = nullptr;
        if (wd && c < wd->dato) wd = nullptr;
        t.pcis_awvalid = aw != nullptr; t.pcis_arvalid = ar != nullptr; t.pcis_wvalid = wd != nullptr;
        if (aw) { t.pcis_awid = aw->id; t.pcis_awaddr = aw->ind; t.pcis_awlen = 0; t.pcis_awsize = 6; t.pcis_awburst = 1; }
        if (ar) { t.pcis_arid = ar->id; t.pcis_araddr = ar->ind; t.pcis_arlen = 0; t.pcis_arsize = 6; t.pcis_arburst = 1; }
        if (wd) { t.pcis_wdata = wd->d; t.pcis_wstrb = ~0ull; t.pcis_wlast = 1; }
        t.pcis_bready = c >= bready_da; t.pcis_rready = c >= rready_da;
        bool dai_o = ocl_avvio_da >= 0 && c >= ocl_avvio_da;
        t.ocl_awvalid = dai_o && !o_aw; t.ocl_awaddr = ocl_a; t.ocl_wvalid = dai_o && !o_w; t.ocl_wdata = 1;
        t.ocl_bready = o_aw && o_w && !o_b; t.ocl_arvalid = 0; t.ocl_rready = 0;
        t.eval();
        // risposte: solo dopo l'indirizzo e il dato presi (in un ciclo prima), nell'ordine
        if (t.pcis_bvalid && t.pcis_bready) {
            Op *b = nullptr;
            for (auto &o : op) if (o.scrive && !o.fatta) { b = &o; break; }
            if (!b || !b->a || !b->w) return sbaglia("PCIS: risposta B prima dell'indirizzo e del dato presi");
            if (t.pcis_bid != b->id) return sbaglia("PCIS: bid diverso dall'awid (canali)");
            if (t.pcis_bresp != 0) return sbaglia("PCIS: bresp diverso da OKAY");
            b->fatta = true;
        }
        if (t.pcis_rvalid && t.pcis_rready) {
            Op *r = nullptr;
            for (auto &o : op) if (!o.scrive && !o.fatta) { r = &o; break; }
            if (!r || !r->a) return sbaglia("PCIS: risposta R prima dell'indirizzo preso");
            if (t.pcis_rid != r->id) return sbaglia("PCIS: rid diverso dall'arid (canali)");
            if (!t.pcis_rlast) return sbaglia("PCIS: rlast basso su una battuta sola (canali)");
            for (int k = 0; k < 8; k++)
                letti[nl * 8 + k] = ((uint64_t)t.pcis_rdata[2 * k + 1] << 32) | t.pcis_rdata[2 * k];
            nl++;
            r->fatta = true;
        }
        if (aw && t.pcis_awready) { aw->a = true; aw->t_a = c; }
        if (ar && t.pcis_arready) { ar->a = true; ar->t_a = c; }
        if (wd && t.pcis_wready) { wd->w = true; wd->t_w = c; }
        bool f_oaw = t.ocl_awvalid && t.ocl_awready, f_ow = t.ocl_wvalid && t.ocl_wready;
        bool f_ob = t.ocl_bvalid && t.ocl_bready;
        if (t.ocl_bvalid && !(o_aw && o_w)) return sbaglia("OCL: bvalid prima dell'indirizzo e del dato presi");
        passo();
        o_aw |= f_oaw; o_w |= f_ow; o_b |= f_ob;
        if (f_oaw && f_ow) info[1] = c;                 // ciclo in cui l'OCL ha preso indirizzo e dato
        bool tutte = o_b;
        for (auto &o : op) tutte = tutte && o.fatta;
        if (tutte) break;
        if (c > 20000) {
            for (auto &o : op)
                if (!o.fatta)
                    return sbaglia(std::string("PCIS (canali): transazione id ") + std::to_string(o.id) +
                                   (o.scrive ? " (scrittura" : " (lettura") + (o.a ? ", indirizzo preso" : "") +
                                   (o.w ? ", dato preso" : "") + ") mai finita");
            return sbaglia("OCL (canali): avvio mai finito");
        }
    }
    t.pcis_awvalid = t.pcis_arvalid = t.pcis_wvalid = t.pcis_bready = t.pcis_rready = 0;
    t.ocl_awvalid = t.ocl_wvalid = t.ocl_bready = 0;
    info[0] = op.empty() ? -1 : op[0].t_a;
    return 0;
}

}  // namespace

int finta_canali(int caso, long d, uint64_t riga_a, uint64_t riga_b, const uint64_t *dati, uint64_t *letti, long *info) {
    auto riempi = [&](VlWide<16> &w, const uint64_t *x) {
        for (int k = 0; k < 8; k++) { w[2 * k] = (uint32_t)x[k]; w[2 * k + 1] = (uint32_t)(x[k] >> 32); }
    };
    auto S = [&](uint64_t riga, uint16_t id, long da, long dato, const uint64_t *x) {
        Op o{true, riga * 64, id, da, dato, {}};
        riempi(o.d, x);
        return o;
    };
    auto L = [&](uint64_t riga, uint16_t id, long da) { return Op{false, riga * 64, id, da, 0, {}}; };
    std::vector<Op> op;
    long br = 0, rr = 0, oc = -1;
    uint32_t oa = 0x44;                                 // avvio: 0x44, o 0x1C (indiretto, IND_ADDR già scritto)
    switch (caso) {
    case 1: op = {S(riga_a, 1, d, 0, dati)}; break;                                  // dato d cicli prima di AW
    case 2: op = {S(riga_a, 1, 0, 0, dati), L(riga_a, 2, 0)}; break;                 // AW e AR insieme
    case 3: op = {S(riga_a, 1, 0, 0, dati), S(riga_b, 2, 0, 0, dati + 8)}; br = d; break;   // bready basso d cicli
    case 4: op = {L(riga_a, 1, 0), L(riga_b, 2, 0)}; rr = d; break;                  // rready basso d cicli
    case 5: op = {S(riga_a, 1, d, d, dati)}; oc = 0; break;                          // avvio OCL al ciclo 0, AW al d
    case 6: op = {S(riga_a, 1, 0, 1, dati)}; oc = d; br = 100; break;                // AW al ciclo 0, avvio OCL al d
    case 7: op = {S(riga_a, 1, d, d, dati)}; oc = 0; oa = 0x1C; break;               // come 5, avvio indiretto
    case 8: op = {S(riga_a, 1, 0, 1, dati)}; oc = d; br = 100; oa = 0x1C; break;     // come 6, avvio indiretto
    default: return sbaglia("finta_canali: caso sconosciuto");
    }
    info[0] = info[1] = -1;
    return motore(op, br, rr, oc, oa, letti, info);
}

// ------------------------------------------------------------------ collegamento con il banco
void finta_collega(int n, Vfnx_cl **m, void (*tick)(void *, int), void *ctx) {
    F.n = n; F.m = m; F.tick = tick; F.ctx = ctx; F.cur = 0;
    F.cicli.assign(n, 0);
    F.st = finta_stat{};
    F.errore.clear();
}
void finta_opzioni(uint64_t seme, int bar4_spezza) { F.caso.seed(seme); F.bar4_spezza = bar4_spezza; }
void finta_perdi_bar4(int n) { F.bar4_perdi = n; }
void finta_limite(long cicli_in_piu) { F.limite = cicli_in_piu ? ora() + cicli_in_piu : 0; }
void finta_forza(int size, int burst) { F.forza_size = size; F.forza_burst = burst; }
void finta_durante(const uint32_t *op, int n) {
    F.durante.assign(op, op + 3 * n); F.durante_i = 0; F.durante_ris.clear(); F.abbandona = false;
}
int finta_durante_ris(uint32_t *out, int max) {
    int n = (int)std::min<size_t>(F.durante_ris.size(), (size_t)max);
    for (int i = 0; i < n; i++) out[i] = F.durante_ris[i];
    return n;
}
finta_stat finta_statistiche() { return F.st; }
const char *finta_errore() { return F.errore.c_str(); }
void finta_azzera_errore() { F.errore.clear(); F.st.oltre_8us = 0; F.st.errori_protocollo = 0; }
long finta_cicli(int f) { return f >= 0 && f < F.n ? F.cicli[f] : -1; }

// ------------------------------------------------------------------ piattaforma.h
extern "C" {
int pf_apri(void) { return pf_apri_n(1); }
int pf_apri_n(int n) { return (n < 1 || n > F.n) ? 1 : 0; }
int pf_scegli(int f) {
    if (f < 0 || f >= F.n) return 1;
    F.cur = f;
    return 0;
}
void pf_chiudi(void) {}
const char *pf_nome(void) { return "finta (CL della fase 3 in Verilator)"; }
int pf_ocl_scrivi(uint32_t off, uint32_t v) { return ocl_scrivi(off, v); }
int pf_ocl_leggi(uint32_t off, uint32_t *v) { return ocl_leggi(off, v); }
int pf_bar4_scrivi(uint64_t off, const void *dati, size_t n) {
    if (n % 4) return 1;
    // la CPU scrive a pezzi da 64 byte allineati (o, con bar4_spezza, da 4 byte); ogni pezzo è una transazione
    if (F.bar4_perdi > 0) { F.bar4_perdi--; return 0; }   // prova: una scrittura postata che non arriva mai
    std::vector<Tr> w;
    size_t fatto = 0;
    while (fatto < n) {                               // pezzi che non passano un confine di 64 byte
        uint64_t a = off + fatto;
        size_t k = std::min<size_t>(n - fatto, 64 - (a % 64));
        if (F.bar4_spezza) k = std::min<size_t>(k, 4);
        w.push_back({a, k, fatto, 0x20});
        fatto += k;
    }
    return chiamata(w, (uint8_t *)dati, true);
}
int pf_bar4_leggi32(uint64_t off, uint32_t *v) {
    uint8_t b[4];
    int r = chiamata({{off, 4, 0, 0x20}}, b, false);
    std::memcpy(v, b, 4);
    return r;
}
int pf_buffer(volatile uint8_t **, uint64_t *) { return 1; }
int pf_dma(int verso, void *dati, size_t n, uint64_t off_scheda) {
    std::vector<Tr> v = spezza(off_scheda, n, 4096, 0x00);
    return chiamata(v, (uint8_t *)dati, verso == 0);
}
int pf_metriche(struct metriche *) { return 1; }
uint64_t pf_ns(void) { return (uint64_t)ora() * 4; }
void pf_rilassa(void) { passo(); }
}
