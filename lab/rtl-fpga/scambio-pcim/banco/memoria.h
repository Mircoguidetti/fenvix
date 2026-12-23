// Memoria dell'host finta, vista da più FPGA attraverso il PCIM, e arbitro delle regole del bus (SCAMBIO.md §5).
// Riprende dalla fase 3a le latenze a scelta e la fotografia dei dati al momento della lettura; in più: molti ID, risposte in
// ordine sparso e mescolate, `ready` a caso, banda limitata, scritture che si vedono in ritardo, fuori ordine e a pezzi, SLVERR.
// Un errore dell'arbitro è un errore della prova. I tempi sono quelli misurati nella 3a solo nella prova "durata".
#pragma once
#include <cstdarg>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <functional>
#include <map>
#include <random>
#include <string>
#include <vector>

struct Caso {                    // un generatore solo per prova: stesso seme, stessa prova
  std::mt19937_64 g;
  explicit Caso(uint64_t s) : g(s) {}
  uint64_t operator()(uint64_t n) { return n ? g() % n : 0; }            // 0..n-1
  uint64_t fra(uint64_t a, uint64_t b) { return a + (*this)(b - a + 1); }
  bool su(unsigned n, unsigned d) { return (*this)(d) < n; }
};

struct Tempi {
  bool misurati = false;         // latenza di lettura dalla tabella M1 della 3a, invece che fra lr0 e lr1
  double k = 1.0; uint32_t extra = 0;    // solo con `misurati`: latenze per k, più `extra` cicli (8 FPGA insieme e l'altro socket, STIMATI in otto.py)
  uint32_t lr0 = 20, lr1 = 400;  // lettura: dall'indirizzo al primo dato
  uint32_t lw0 = 5, lw1 = 80;    // conferma di scrittura
  uint32_t v0 = 0, v1 = 0;       // quanto dopo l'ultimo dato una scrittura si vede
  bool in_ordine = true;         // le scritture di una FPGA si vedono nell'ordine in cui sono partite
  bool pezzi = false;            // una riga si vede a pezzi da 8 byte
  bool mescola = true;           // risposte in ordine sparso e mescolate fra ID
  uint32_t pronto = 8;           // `ready` alto pronto/8 dei cicli
  bool aw_aspetta_w = false;     // la shell prende un indirizzo di scrittura solo quando vede il suo dato: AXI4 lo permette
  size_t letture = 32;           // quante ne regge insieme
  double banda_r = 1.0, banda_w = 1.0;   // righe per ciclo e per FPGA
};

struct Memoria {
  std::vector<uint8_t> m;
  uint64_t base;                 // indirizzo per il bus del primo byte
  uint64_t ciclo = 0;
  Tempi t;
  Caso &caso;
  int errori = 0;
  std::string primo;

  struct Scritta { uint64_t ind; uint64_t strb; uint8_t d[64]; };
  std::multimap<uint64_t, Scritta> in_arrivo;                  // quando si vede -> cosa
  struct Anello { uint64_t scritte = 0, letto = 0; };          // conto di righe scritte e liberate, da parte dell'arbitro
  struct Raffica { uint64_t ind; int n, fatte; uint64_t num; bool rotta; };
  struct Lettura { uint64_t ind; int n, fatte; uint64_t foto, pronta; bool rotta, vista; std::vector<uint8_t> d; bool credibile = false; };
  struct Battuta { uint64_t strb; uint8_t d[64]; bool ultima; };
  struct Porta {
    std::deque<Raffica> aw;
    std::deque<Battuta> w;                                     // dati arrivati prima del loro indirizzo
    std::deque<std::pair<uint64_t, int>> b;                    // conferma: quando, risposta
    std::map<int, Lettura> r;
    int id_ora = -1;                                           // la lettura che sta rispondendo
    bool rv = false; double gettoni_r = 0, gettoni_w = 0;
    uint64_t ultima_vista = 0, ultima_b = 0, w_ferma = 0;
    // segnali del ciclo prima, per la regola "fermo finché ready non arriva"
    bool p_aw = false, p_w = false, p_ar = false; uint64_t s_aw = 0, s_ar = 0, s_wstrb = 0; int l_aw = 0, l_ar = 0, i_ar = 0; uint32_t s_w[16]{}; bool s_wl = false;
    uint64_t sguardi = 0, righe_r = 0, righe_w = 0, aw_tot = 0, ar_tot = 0, max_volo = 0;
    int guasta_w = -1, guasta_r = -1;                          // fra quante scritture / letture dare SLVERR (-1 mai)
    uint64_t ultimo_moto = 0;
    uint64_t dati_aw[3]{}, niente_da = ~0ull;     // indirizzi dati finora, al ciclo prima e a quello prima ancora; quanti erano quando il modulo ha detto `niente`
  } p[8];

  // disposizione: serve all'arbitro per sapere di chi è ogni indirizzo
  int n = 0, a = 9; uint32_t pos0 = 0; uint64_t zona = 0;
  std::vector<uint64_t> zona_di;                               // indirizzo della zona di ogni lettore (9)
  Anello an[9][9];                                             // [scrive][legge]
  uint32_t camp_coda[9][9], camp_letto[9][9];                  // ultimo campanello suonato
  bool acceso = false;
  // per le prove dirette: la prima riga scritta dalla FPGA 0 alla 1 si vede dopo 600 cicli; la seconda lettura di righe della 1 dura 3.000 cicli
  int rovina = 0, lenta = 0, viste_1 = 0;
  bool aw_chiuso = false, w_chiuso = false;                    // la shell non prende indirizzi, o dati, di scrittura
  // SLVERR con dati credibili invece di 0xEE. `rompi`: questa lettura (FPGA, ID, indirizzo) va male? `bugia`: cambia i suoi dati veri
  std::function<bool(int, int, uint64_t)> rompi; std::function<void(uint8_t *)> bugia;

  Memoria(size_t byte, uint64_t b, Caso &c) : m(byte), base(b), caso(c) {}

  void male(const char *f, ...) __attribute__((format(printf, 2, 3))) {
    char s[400]; va_list v; va_start(v, f); vsnprintf(s, sizeof s, f, v); va_end(v);
    if (!errori++) primo = "ciclo " + std::to_string(ciclo) + ": " + s;
  }
  void disponi(int n_, int a_, uint32_t pos0_, const uint64_t fis[9]) {
    n = n_; a = a_; pos0 = pos0_; zona = (uint64_t)1024 << a; zona_di.assign(fis, fis + 9);
    for (auto &x : an) for (auto &y : x) y = Anello{};
    for (int i = 0; i < 9; i++) for (int j = 0; j < 9; j++) camp_coda[i][j] = camp_letto[i][j] = pos0;
  }
  int lettore(uint64_t ind) const { for (int i = 0; i < 9; i++) if ((i < n || i == 8) && ind >= zona_di[i] && ind < zona_di[i] + zona) return i; return -1; }

  void applica(const Scritta &s) { for (int i = 0; i < 64; i++) if (s.strb >> i & 1) m[s.ind - base + i] = s.d[i]; }
  void avanza() {                                              // inizio del ciclo: le scritture che si vedono da adesso
    ciclo++;
    while (!in_arrivo.empty() && in_arrivo.begin()->first <= ciclo) { applica(in_arrivo.begin()->second); in_arrivo.erase(in_arrivo.begin()); }
  }
  uint32_t latenza(int righe) {
    if (!t.misurati) return (uint32_t)caso.fra(t.lr0, t.lr1);
    // M1 della 3a (corsa-21-12.txt r. 20-26): cicli per n righe, meno le n righe stesse
    static const int nn[] = {1, 2, 4, 8, 16, 32, 64}, c[] = {288, 294, 304, 315, 334, 344, 416};
    int i = 0; while (i < 6 && nn[i] < righe) i++;
    return (uint32_t)((c[i] - nn[i]) * t.k) + t.extra;
  }

  // l'host scrive il suo campanello: l'arbitro ne ha bisogno per sapere quali posti sono liberi
  void campanello_host(int f, uint64_t v) { an[f][8].letto = ((uint32_t)(v >> 24) - pos0) & 0xFFFFFF; }

  template <class M> void guida(int f, M *x) {                 // ingressi del modulo, prima del fronte
    Porta &q = p[f];
    x->m_awready = !aw_chiuso && (!t.aw_aspetta_w || x->m_wvalid || !q.w.empty()) && caso.su(t.pronto, 8);
    q.gettoni_w = std::min(q.gettoni_w + t.banda_w, 4.0);
    x->m_wready = !w_chiuso && q.gettoni_w >= 1.0 && caso.su(t.pronto, 8);
    x->m_arready = q.r.size() < t.letture && caso.su(t.pronto, 8);
    x->m_bvalid = 0; x->m_bresp = 0; x->m_bid = 0;
    if (!q.b.empty() && q.b.front().first <= ciclo) { x->m_bvalid = 1; x->m_bresp = q.b.front().second; }
    q.gettoni_r = std::min(q.gettoni_r + t.banda_r, 4.0);
    q.rv = false; x->m_rvalid = 0; x->m_rlast = 0;
    for (auto &l : q.r) if (!l.second.vista && l.second.foto <= ciclo) {
      l.second.vista = true; l.second.d.assign(l.second.n * 64, 0xEE);
      if (!l.second.rotta || l.second.credibile) memcpy(l.second.d.data(), &m[l.second.ind - base], l.second.d.size());
      if (l.second.credibile && bugia) bugia(l.second.d.data());
    }
    if (q.gettoni_r < 1.0) return;
    if (q.id_ora < 0 || t.mescola) {
      std::vector<int> v; uint64_t prima = ~0ull; int chi = -1;
      for (auto &l : q.r) if (l.second.pronta <= ciclo) { v.push_back(l.first); if (l.second.pronta < prima) { prima = l.second.pronta; chi = l.first; } }
      if (v.empty()) return;
      if (!t.mescola) q.id_ora = chi;
      else if (q.id_ora < 0 || q.r[q.id_ora].pronta > ciclo || caso.su(1, 4)) q.id_ora = v[caso(v.size())];
    }
    Lettura &l = q.r[q.id_ora];
    q.rv = true; x->m_rvalid = 1; x->m_rid = q.id_ora; x->m_rresp = l.rotta ? 2 : 0; x->m_rlast = l.fatte + 1 == l.n;
    memcpy(&x->m_rdata, &l.d[l.fatte * 64], 64);
  }

  template <class M> void campiona(int f, M *x) {              // dopo eval, prima del fronte: strette di mano e regole
    Porta &q = p[f];
    if (!x->m_rready || !x->m_bready) male("FPGA %d: RREADY o BREADY basso", f);
    if (q.p_aw && (!x->m_awvalid || x->m_awaddr != q.s_aw || x->m_awlen != q.l_aw)) male("FPGA %d: AW cambia mentre aspetta", f);
    if (q.p_ar && (!x->m_arvalid || x->m_araddr != q.s_ar || x->m_arlen != q.l_ar || x->m_arid != q.i_ar)) male("FPGA %d: AR cambia mentre aspetta", f);
    if (q.p_w && (!x->m_wvalid || x->m_wstrb != q.s_wstrb || (bool)x->m_wlast != q.s_wl || memcmp(&x->m_wdata, q.s_w, 64))) male("FPGA %d: W cambia mentre aspetta", f);
    q.p_aw = x->m_awvalid && !x->m_awready; q.s_aw = x->m_awaddr; q.l_aw = x->m_awlen;
    q.p_ar = x->m_arvalid && !x->m_arready; q.s_ar = x->m_araddr; q.l_ar = x->m_arlen; q.i_ar = x->m_arid;
    q.p_w = x->m_wvalid && !x->m_wready; q.s_wstrb = x->m_wstrb; q.s_wl = x->m_wlast; memcpy(q.s_w, &x->m_wdata, 64);
    if (x->m_awvalid || x->m_wvalid || x->m_arvalid) q.ultimo_moto = ciclo;

    // i dati possono passare prima del loro indirizzo, ma non partire prima che si alzi
    if (x->m_wvalid && x->m_wready) {
      q.gettoni_w -= 1.0; q.righe_w++; q.w_ferma = 0;
      if (q.aw.empty() && !x->m_awvalid) male("FPGA %d: dato di scrittura senza indirizzo", f);
      Battuta z; z.strb = x->m_wstrb; z.ultima = x->m_wlast; memcpy(z.d, &x->m_wdata, 64); q.w.push_back(z);
    } else if (!q.aw.empty() && !x->m_wvalid) { if (++q.w_ferma > 16) { male("FPGA %d: WVALID manca da 16 cicli", f); q.w_ferma = 0; } }
    if (x->m_awvalid && x->m_awready) {
      q.aw_tot++;
      int len = x->m_awlen + 1; uint64_t ind = x->m_awaddr;
      if (x->m_awsize != 6 || x->m_awburst != 1) male("FPGA %d: AWSIZE o AWBURST sbagliato", f);
      if (x->m_awid != 0) male("FPGA %d: AWID diverso", f);
      if ((ind & 63) && len != 1) male("FPGA %d: raffica non allineata", f);
      if ((ind & ~63ull) / 4096 != ((ind & ~63ull) + 64 * len - 1) / 4096) male("FPGA %d: scrittura oltre 4 KB", f);
      int l = lettore(ind);
      if (l < 0 || (ind & ~63ull) + 64 * len > zona_di[l] + zona) male("FPGA %d: scrittura fuori posto a 0x%lx", f, (unsigned long)ind);
      if (!acceso) male("FPGA %d: scrittura a moduli fermi", f);
      bool rotta = q.guasta_w == 0; if (q.guasta_w >= 0) q.guasta_w--;
      q.aw.push_back({ind, len, 0, q.aw_tot, rotta});
      if (q.aw.size() + q.b.size() > 32) male("FPGA %d: più di 32 scritture in volo", f);
    }
    while (!q.w.empty() && !q.aw.empty()) { dato(f, q, q.w.front()); q.w.pop_front(); }
    if (x->m_bvalid) q.b.pop_front();
    q.dati_aw[2] = q.dati_aw[1]; q.dati_aw[1] = q.dati_aw[0]; q.dati_aw[0] = q.aw_tot + (x->m_awvalid && !x->m_awready);

    if (x->m_arvalid && x->m_arready) {
      q.ar_tot++; q.sguardi += x->m_arid >= 24;
      int len = x->m_arlen + 1; uint64_t ind = x->m_araddr;
      if (x->m_arsize != 6 || x->m_arburst != 1) male("FPGA %d: ARSIZE o ARBURST sbagliato", f);
      if (ind & 63) male("FPGA %d: lettura non allineata", f);
      if (ind / 4096 != (ind + 64 * len - 1) / 4096) male("FPGA %d: lettura oltre 4 KB", f);
      if (q.r.count(x->m_arid)) male("FPGA %d: ARID %d già in volo", f, (int)x->m_arid);
      if (lettore(ind) != f || lettore(ind + 64 * len - 1) != f) male("FPGA %d: lettura fuori posto a 0x%lx", f, (unsigned long)ind);
      if (!acceso) male("FPGA %d: lettura a moduli fermi", f);
      uint32_t lr = latenza(len);
      if (lenta && f == 1 && ind - zona_di[1] < 8 * ((uint64_t)64 << a) && ++viste_1 == 2) { lr = 3000; lenta = 0; }
      bool cr = rompi && rompi(f, x->m_arid, ind), rotta = q.guasta_r == 0 || cr; if (q.guasta_r >= 0) q.guasta_r--;
      q.r[x->m_arid] = {ind, len, 0, ciclo + 1 + (t.misurati ? lr / 2 : caso(lr)), ciclo + lr, rotta, false, {}, cr};
      if (q.r.size() > 32) male("FPGA %d: più di 32 letture in volo", f);
      q.max_volo = std::max<uint64_t>(q.max_volo, q.r.size());
    }
    if (q.rv) {                                                // RREADY è sempre alto
      q.gettoni_r -= 1.0; q.righe_r++;
      Lettura &l = q.r[q.id_ora];
      if (++l.fatte == l.n) { q.r.erase(q.id_ora); q.id_ora = -1; }
    }
  }

  void dato(int f, Porta &q, const Battuta &x) {
    Raffica &w = q.aw.front();
    uint64_t riga = (w.ind & ~63ull) + 64 * (uint64_t)w.fatte, strb = x.strb;
    Scritta s; s.ind = riga; s.strb = strb; memcpy(s.d, x.d, 64);
    int l = lettore(riga);
    if (l >= 0) {
      uint64_t off = riga - zona_di[l], ab = (uint64_t)64 << a;
      if (off >= 8 * ab) {                                     // un campanello
        int posto = (int)(w.ind & 63) / 8;
        if (off != 8 * ab || (w.ind & 7)) male("FPGA %d: campanello fuori posto", f);
        if (strb != 0xFFull << (w.ind & 63)) male("FPGA %d: AWADDR 0x%lx non è il primo byte scritto (WSTRB %016lx)", f, (unsigned long)w.ind, (unsigned long)strb);
        if (l == f) male("FPGA %d: suona a sé stessa", f);
        if (posto != f) male("FPGA %d: suona nel posto %d", f, posto);
        uint64_t v; memcpy(&v, s.d + 8 * posto, 8);
        uint32_t coda = v & 0xFFFFFF, let = v >> 24 & 0xFFFFFF;
        if (((coda - pos0) & 0xFFFFFF) != (an[f][l].scritte & 0xFFFFFF)) male("FPGA %d: campanello per %d con coda %u e %lu righe scritte", f, l, coda, (unsigned long)an[f][l].scritte);
        if (((let - camp_letto[f][l]) & 0xFFFFFF) >> 23) male("FPGA %d: letto torna indietro", f);
        if (coda != camp_coda[f][l] && w.num > q.niente_da) male("FPGA %d: ha detto `niente`, e poi suona una cosa nuova", f);
        camp_coda[f][l] = coda; camp_letto[f][l] = let; an[l][f].letto = (let - pos0) & 0xFFFFFF;
      } else {                                                 // una riga di un anello: sempre la prossima, e in un posto già letto
        int posto = (int)(off / ab);
        if (posto != f || l == f) male("FPGA %d: scrive nell'anello %d di %d", f, posto, l);
        else {
          if (w.num > q.niente_da) male("FPGA %d: ha detto `niente`, e poi scrive una riga", f);
          Anello &z = an[f][l];
          if (strb != ~0ull) male("FPGA %d: WSTRB non pieno", f);
          if (off % ab / 64 != ((pos0 + z.scritte) & ((1u << a) - 1))) male("FPGA %d: riga fuori ordine nell'anello di %d", f, l);
          z.scritte++;
          uint32_t usati = (uint32_t)(z.scritte - z.letto) & 0xFFFFFF;
          if (usati > (1u << a)) male("FPGA %d: riga su un posto non ancora letto da %d", f, l);
        }
      }
    }
    if (x.ultima != (w.fatte + 1 == w.n)) male("FPGA %d: WLAST sbagliato", f);
    if (!w.rotta && l >= 0) {
      uint64_t q0 = ciclo + 1 + caso.fra(t.v0, t.v1);
      if (t.in_ordine) q0 = q.ultima_vista = std::max(q.ultima_vista, q0);
      if (t.pezzi) for (int i = 0; i < 8; i++) {
        Scritta z = s; z.strb = strb & 0xFFull << (8 * i);
        if (z.strb) in_arrivo.emplace(ciclo + 1 + caso.fra(t.v0, t.v1), z);
      } else {
        if (rovina && f == 0 && l == 1 && riga - zona_di[1] < 8 * ((uint64_t)64 << a)) { q0 += 600; rovina = 0; }
        in_arrivo.emplace(q0, s);
      }
    }
    if (++w.fatte == w.n) {
      uint64_t q1 = q.ultima_b = std::max(q.ultima_b, ciclo + 1 + caso.fra(t.lw0, t.lw1));
      q.b.push_back({q1, w.rotta ? 2 : 0});
      q.aw.pop_front();
    }
  }
  // quello che dice il registro di stato, letto a ogni ciclo: `niente` racconta due cicli fa. `ingresso`: da allora la macchina ha dato qualcosa
  template <class M> void stato(int f, M *x, uint32_t st, bool ingresso, bool letto) {
    if (letto && !(st & 1) && (x->rx_v || x->cred_v || x->tx_pronto)) male("FPGA %d: parla con la macchina da spenta", f);
    if (st & 2 && (!vuota(f) || x->m_awvalid || x->m_wvalid || x->m_arvalid)) male("FPGA %d: dice `fermo` con qualcosa in volo", f);
    if (ingresso) p[f].niente_da = ~0ull;
    else if (st & 4 && p[f].niente_da == ~0ull) p[f].niente_da = p[f].dati_aw[2];
  }
  bool vuota(int f) const { return p[f].aw.empty() && p[f].w.empty() && p[f].b.empty() && p[f].r.empty(); }
};
