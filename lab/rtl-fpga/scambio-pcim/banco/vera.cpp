// Da 1 a 8 macchine v4 vere, ognuna con il suo scambio, la memoria finta (memoria.h) e il programma host vero (fnxs_host.h): ingressi,
// uscite, parole della fermata e crediti passano tutti dagli anelli. Il confronto con il modello C++ del core v4 lo fa vera.py.
#include "Vvera_top.h"
#include "verilated.h"
#include "../host/fnxs_host.h"
#include "memoria.h"
#include <algorithm>
#include <memory>
#include <stdexcept>
double sc_time_stamp() { return 0; }
namespace {
constexpr int H = 8;
constexpr uint32_t REG = 0x80000000u, PARTENZE = REG | 5u << 28;
enum { G_AVVIO = 1, G_ERRORI = 3, G_N = 7, G_MASCHERA = 8, G_FERMI = 10 };
enum { STATO, INGRESSO, FERMATA, USCITA };
struct Lotto { int tipo, da, a, loc_a, loc_da, voci; };
struct Gruppo { std::vector<uint16_t> w; };

struct Vera {
  int F; Caso caso; Memoria mem; fnxs_host h{};
  std::vector<std::unique_ptr<Vvera_top>> x;
  std::vector<Lotto> lotti; std::vector<int> ing, viaggio; int n_usc = 0, Q = 1; bool ferma = false;
  std::string errore;
  std::map<std::pair<uint32_t, int>, std::vector<uint8_t>> avute;                  // {k, lotto} -> righe, della corsa in corso
  std::map<uint32_t, int> quante;
  uint16_t corsa_n = 0; uint32_t j0 = 0, prossimo = 0; size_t meta = 0; int modo = 0; const uint16_t *gr = nullptr; long ng = 0, pg = 0;
  uint64_t host_prossimo = 0; int host_ogni = 20;
  std::vector<int64_t> avvio;
  uint64_t c_lotti = 0, c_ril = 0, c_cicli = 0;
  [[noreturn]] void male(const std::string &s) { throw std::runtime_error("ciclo " + std::to_string(mem.ciclo) + ": " + s + (mem.errori ? " | " + mem.primo : "")); }

  Vera(int F_, uint64_t seme, int a, const Tempi &t, int ogni) : F(F_), caso(seme), mem(9 * ((size_t)2048 << a) + 4096, 0x4000000000ull, caso), host_ogni(ogni) {
    Verilated::randReset(2); Verilated::randSeed((int)(seme % 0x7FFFFFFE) + 1);
    mem.t = t; h.n = h.tutte = F; h.a = a;
    for (int i = 0; i < 9; i++) { uint64_t off = (uint64_t)i * ((uint64_t)2048 << a); h.vir[i] = &mem.m[off]; h.fis[i] = mem.base + off; }
    for (auto &b : mem.m) b = (uint8_t)caso.g();
    h.p.ctx = this;
    h.p.leggi = [](void *q, int f, unsigned r) { return ((Vera *)q)->reg(f, r, false, 0); };
    h.p.scrivi = [](void *q, int f, unsigned r, uint32_t v) { ((Vera *)q)->reg(f, r, true, v); };
    h.p.aspetta_us = [](void *q, unsigned us) { for (unsigned i = 0; i < us * 4; i++) ((Vera *)q)->passo(); };
    avvio.assign(F, -1);
    for (int f = 0; f < F; f++) { x.emplace_back(new Vvera_top); x[f]->rst = x[f]->rst_core = 1; }
    for (int i = 0; i < 4; i++) passo();
    for (auto &v : x) v->rst = v->rst_core = 0;
    passo();
  }
  ~Vera() { for (auto &v : x) v->final(); }

  // un ciclo della sola FPGA f, con il bus fermo: serve ai lunghi caricamenti dalla porta dell'host
  void da_sola(int f) {
    auto &v = *x[f]; v.clk = 0; v.m_awready = v.m_wready = v.m_arready = v.m_bvalid = v.m_rvalid = 0; v.eval(); v.clk = 1; v.eval();
  }
  void scrivi(int f, uint32_t a, uint64_t d) {
    auto &v = *x[f]; v.h_req = v.h_we = 1; v.h_addr = a; v.h_wd = d; da_sola(f); v.h_req = v.h_we = 0;
    if (!v.h_ack) male("porta dell'host: manca la risposta a una scrittura");
  }
  uint64_t leggi(int f, uint32_t a) {
    auto &v = *x[f]; v.h_req = 1; v.h_we = 0; v.h_addr = a; da_sola(f); v.h_req = 0;
    if (!v.h_ack) male("porta dell'host: manca la risposta a una lettura");
    return v.h_rd;
  }
  uint32_t reg(int f, unsigned r, bool we, uint32_t v) {
    x[f]->c_req = 1; x[f]->c_we = we; x[f]->c_addr = r; x[f]->c_wd = v; passo(); x[f]->c_req = 0; return x[f]->c_rd;
  }
  void passo() {
    mem.avanza(); c_cicli++;
    for (int f = 0; f < F; f++) {
      auto &v = *x[f]; v.clk = 0; mem.guida(f, &v);
      bool via = avvio[f] >= 0 && (int64_t)mem.ciclo >= avvio[f];
      if (via) { v.h_req = v.h_we = 1; v.h_addr = REG | G_AVVIO; v.h_wd = corsa_n; avvio[f] = -1; }
      v.eval();
      if (!v.rst) mem.campiona(f, &v);
      v.clk = 1; v.eval();
      if (via) v.h_req = v.h_we = 0;
    }
    if (mem.errori) male("bus");
  }

  // ------------------------------------------------------------------ il programma host
  int nuovo_host_dopo = 0;
  void accendi() { mem.disponi(F, h.a, 0, h.fis); mem.acceso = true; if (fnxs_accendi(&h)) male("accensione"); std::fill(viaggio.begin(), viaggio.end(), 0); }
  void spegni() {
    if (fnxs_spegni(&h)) male("fermo non arriva");
    mem.acceso = false;
    for (int f = 0; f < F; f++) if (!mem.vuota(f)) male("fermo con qualcosa in volo");
  }
  void rst(bool anche_moduli) {
    for (auto &v : x) { v->rst_core = 1; v->rst = anche_moduli; }
    passo(); passo();
    for (auto &v : x) v->rst_core = v->rst = 0;
    if (anche_moduli) passo();             // `fermo` torna alto un ciclo dopo `rst`: qui l'host legge senza ritardo, sulla scheda no
  }
  void host() {
    if (mem.ciclo < host_prossimo) return;
    host_prossimo = mem.ciclo + caso.fra(1, host_ogni);
    static thread_local fnxs_lotto l;
    for (int f = 0; f < F; f++) {
      while (fnxs_ricevi(&h, f, &l)) {
        if (l.lotto >= lotti.size() || lotti[l.lotto].a >= 0 || lotti[l.lotto].da != f) male("all'host un lotto che non è suo");
        Lotto &o = lotti[l.lotto];
        if ((int)l.righe != (o.voci + 31) / 32) male("lotto per l'host con le righe sbagliate");
        if (l.corsa == corsa_n) { avute[{l.k, l.lotto}].assign(l.d, l.d + 64 * l.righe); quante[l.k]++; }
        fnxs_rendi(&h, f, (uint16_t)o.loc_da); c_lotti++;
      }
      uint16_t n; while (fnxs_credito(&h, f, &n)) if (--viaggio.at(n) < 0) male("un credito di troppo all'host");
    }
    while (gr && (long)(prossimo - j0) < ng) {
      if (modo == 2 && prossimo != j0 && n_usc && quante_uscite(prossimo - 1) < n_usc) break;
      bool tutti = true;
      while (meta < ing.size()) {
        int i = ing[meta]; Lotto &o = lotti[i];
        if (viaggio[i] >= Q) { tutti = false; break; }
        const uint16_t *w = gr + (long)(prossimo - j0) * pg; for (size_t z = 0; z < meta; z++) w += lotti[ing[z]].voci;
        std::vector<uint16_t> d((o.voci + 31) / 32 * 32, 0xDEAD); std::copy(w, w + o.voci, d.begin());
        if (fnxs_manda(&h, o.a, (uint16_t)o.loc_a, corsa_n, prossimo, (unsigned)(d.size() / 32), d.data()) != 1) { tutti = false; break; }
        viaggio[i]++; meta++; c_lotti++;
      }
      if (!tutti) break;
      meta = 0; prossimo++;
    }
    fnxs_gira(&h);
    if (h.errore) male("errore dell'host " + std::to_string(h.errore));
    for (int f = 0; f < F; f++) { uint64_t v; memcpy(&v, h.vir[f] + fnxs_off_camp(h.a) + 8 * f, 8); if (v >> 48 == h.sessione) mem.campanello_host(f, v); }
  }
  int quante_uscite(uint32_t k) { int n = 0; for (size_t i = 0; i < lotti.size(); i++) if (lotti[i].tipo == USCITA) n += (int)avute.count({k, (int)i}); return n; }

  // ------------------------------------------------------------------ corsa
  void prepara(uint32_t N, uint32_t mas, int modo_, const uint16_t *g, long n, long p, uint32_t numero, int sfalsa, uint32_t da_j) {
    j0 = prossimo = da_j; meta = 0; modo = modo_; gr = modo ? g : nullptr; ng = n; pg = p; corsa_n = (uint16_t)numero; avute.clear(); quante.clear();
    for (int f = 0; f < F; f++) {
      scrivi(f, REG | G_N, N); scrivi(f, REG | G_MASCHERA, mas); scrivi(f, REG | G_FERMI, modo == 0);
      avvio[f] = (int64_t)(mem.ciclo + 1 + caso(sfalsa + 1));
    }
  }
  void corsa(uint32_t fine, int64_t limite) {
    int per_k = 0; for (auto &o : lotti) per_k += o.a < 0;
    uint64_t t0 = mem.ciclo;
    for (;;) {
      passo(); host();
      bool ok = true;
      for (int f = 0; f < F; f++) ok &= avvio[f] < 0 && x[f]->o_stato == 0;
      for (uint32_t k = fine - 1; ok && k != j0 - 1; k--) { auto i = quante.find(k); ok = per_k == 0 || (i != quante.end() && i->second == per_k); }
      if (ok) break;
      if ((int64_t)(mem.ciclo - t0) > limite) male("macchina bloccata");
    }
    for (int f = 0; f < F; f++) {
      if (x[f]->o_j != fine) male("FPGA " + std::to_string(f) + " ferma con j = " + std::to_string(x[f]->o_j) + ", il modello con " + std::to_string(fine));
      if (x[f]->o_errore) male("errore acceso nella macchina " + std::to_string(f));
    }
    gr = nullptr;
  }
  void svuota() {                                               // ISA §5.6: nessuna copia in viaggio, da nessuna parte
    for (int i = 0; i < 400; i++) {
      for (int z = 0; z < 500; z++) { passo(); host(); }
      bool v = fnxs_niente(&h); for (int n : viaggio) v &= n == 0;
      for (int f = 0; v && f < F; f++) for (auto &o : lotti) if (v && o.da == f && leggi(f, PARTENZE | (uint32_t)o.loc_da << 1)) v = false;
      if (!v) continue;
      for (int f = 0; f < F; f++) { uint32_t e = reg(f, 4, false, 0); if (e) male("errori dello scambio " + std::to_string(e)); c_ril += reg(f, 22, false, 0); }
      return;
    }
    male("il trasporto non si vuota");
  }
};
thread_local std::string err;
template <class G> int prova(void *b, G g) { try { g(*(Vera *)b); return 0; } catch (std::exception &e) { err = e.what(); return 1; } }
}  // namespace

extern "C" {
void *v_nuovo(int F, uint64_t seme, int a, const double *t, int ogni) {
  Tempi q; q.lr0 = (uint32_t)t[0]; q.lr1 = (uint32_t)t[1]; q.v1 = (uint32_t)t[2]; q.in_ordine = t[3] != 0; q.pezzi = t[4] != 0; q.pronto = (uint32_t)t[5]; q.misurati = t[6] != 0;
  if (q.misurati) { q.banda_r = 0.79; q.banda_w = 0.894; q.lw0 = q.lw1 = 52; }
  try { return new Vera(F, seme, a, q, ogni); } catch (std::exception &e) { err = e.what(); return nullptr; }
}
const char *v_errore() { return err.c_str(); }
void v_libera(void *b) { delete (Vera *)b; }
void v_lotti(void *b, int n, const int *v, int Q) {
  auto &x = *(Vera *)b; x.Q = Q; x.lotti.clear(); x.ing.clear(); x.n_usc = 0;
  for (int i = 0; i < n; i++, v += 6) { x.lotti.push_back({v[0], v[1], v[2], v[3], v[4], v[5]}); if (v[0] == INGRESSO) x.ing.push_back(i); x.n_usc += v[0] == USCITA; }
  x.viaggio.assign(n, 0);
}
int v_scritture(void *b, int f, const uint32_t *a, const uint64_t *d, long n) { return prova(b, [&](Vera &x) { for (long i = 0; i < n; i++) x.scrivi(f, a[i], d[i]); }); }
int v_leggi(void *b, int f, uint32_t a, uint64_t *d) { return prova(b, [&](Vera &x) { *d = x.leggi(f, a); }); }
int v_leggi_tanti(void *b, int f, const uint32_t *a, uint64_t *d, long n) { return prova(b, [&](Vera &x) { for (long i = 0; i < n; i++) d[i] = x.leggi(f, a[i]); }); }
int v_accendi(void *b) { return prova(b, [&](Vera &x) { x.spegni(); x.accendi(); }); }
int v_prepara(void *b, uint32_t N, uint32_t mas, int modo, const uint16_t *g, long ng, long pg, uint32_t numero, int sfalsa, uint32_t j0) {
  return prova(b, [&](Vera &x) { x.prepara(N, mas, modo, g, ng, pg, numero, sfalsa, j0); }); }
int v_corsa(void *b, uint32_t fine, int64_t limite) { return prova(b, [&](Vera &x) { x.corsa(fine, limite); }); }
int v_uscita(void *b, uint32_t k, int lotto, uint16_t *w) {
  auto &x = *(Vera *)b; auto i = x.avute.find({k, lotto}); if (i == x.avute.end()) return 1;
  memcpy(w, i->second.data(), 2 * (size_t)x.lotti[lotto].voci); return 0;
}
int v_passa(void *b, int64_t n) { return prova(b, [&](Vera &x) { for (int64_t i = 0; i < n; i++) { x.passo(); x.host(); } }); }
int v_svuota(void *b) { return prova(b, [&](Vera &x) { x.svuota(); }); }
// il programma host cade: se ne perde tutto lo stato. Quello nuovo spegne, dà rst ai core (e ricarica l'AFI, se chiesto) e riaccende.
// `senza_rst`: il guasto della regola 8, deve far fallire la prova
int v_cade(void *b, int afi, int senza_rst) {
  return prova(b, [&](Vera &x) {
    fnxs_host z = x.h; memset(&x.h, 0, sizeof x.h); x.h.p = z.p; x.h.n = z.n; x.h.tutte = z.tutte; x.h.a = z.a; memcpy(x.h.vir, z.vir, sizeof z.vir); memcpy(x.h.fis, z.fis, sizeof z.fis);
    x.gr = nullptr; std::fill(x.avvio.begin(), x.avvio.end(), -1);
    x.spegni(); if (!senza_rst) x.rst(afi != 0); x.accendi();
  });
}
uint64_t v_conto(void *b, int i) { auto &x = *(Vera *)b; return i == 0 ? x.c_cicli : i == 1 ? x.c_lotti : x.c_ril; }
}
