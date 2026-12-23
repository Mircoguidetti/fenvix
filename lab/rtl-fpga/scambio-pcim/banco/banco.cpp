// Banco dello scambio: 1-8 moduli fnxs_scambio, macchine finte (lotti e crediti a caso), la parte host vera (fnxs_host.h) e la
// memoria finta con l'arbitro del bus (memoria.h). Ogni lotto e ogni credito deve arrivare una volta sola, giusto, in ordine per coppia.
//   banco <famiglia> <primo seme> <quanti> [parola=valore ...]      una riga per corsa fallita, una di riassunto; esce 1 se ne fallisce una
#include "Vfnxs_scambio.h"
#include "verilated.h"
#include "../host/fnxs_host.h"
#include "memoria.h"
#include <algorithm>
#include <array>
#include <memory>
#include <set>
#include <sstream>
#ifndef POS0
#define POS0 0
#endif
double sc_time_stamp() { return 0; }
using Modulo = Vfnxs_scambio;
static const int H = 8;
static std::map<std::string, double> opz;                      // parola=valore, per cambiare una famiglia a mano
static double op(const char *n, double d) { auto i = opz.find(n); return i == opz.end() ? d : i->second; }

struct Conf {
  int n = 2, a = 9, canali = 2, lotti = 30, righe = 20, q = 2;  // canali per coppia, lotti per canale, righe al più, copie
  int attesa_credito = 200, attesa_min = 0, buchi = 2;          // ritardo al più, e almeno, di un credito; buchi in tx: 0-8 su 8
  int rx_ferma = 0, rx_lunga = 20;                              // rx_pronto: quante volte su 256 si ferma, e per quanto al più
  int host_ogni = 20, host_pausa = 0;                           // cicli fra due giri dell'host; pausa lunga, ogni tanto
  int stessa = 1;                                               // la FPGA manda anche a sé stessa
  int riavvii = 0;                                              // spegnimenti in mezzo al traffico
  uint32_t cadenza = 0;
  Tempi t;
};
struct Lotto { int can; uint16_t corsa; uint32_t k; int righe; std::vector<uint32_t> d; };
struct Canale { int s, d; uint16_t ld, ls; int q, cred, rimasti, righe = 0; uint64_t arrivo = 0; };   // righe: 0 = a caso; arrivo: dell'ultimo lotto

struct Corsa {
  Conf c; Caso caso; Memoria mem;
  std::vector<std::unique_ptr<Modulo>> x;
  fnxs_host h{};
  std::vector<Canale> can;
  std::map<uint16_t, int> arrivo[9], parte[9];                 // numero del lotto -> canale, per chi riceve e per chi manda
  std::deque<Lotto> attesi[9][9];
  std::string male_s;
  uint64_t moto = 0, lotti_ok = 0, crediti_ok = 0, host_prossimo = 0, riletture = 0, righe_ok = 0;
  uint64_t tot_mess = 0, tot_righe = 0, righe_a_host = 0, righe_da_host = 0;
  bool traffico = false, rilegge_ok = false;
  uint64_t ritardo_credito[9]{};                               // da quando un lotto arriva a quando chi l'ha mandato ha il credito, al più
  uint64_t prima_tx = 0, ultima_tx = 0, prima_rx = 0, ultima_rx = 0;      // per la prova "durata"
  struct Macchina {                                            // la macchina finta di una FPGA
    bool tx = false; Lotto l; int riga = 0; int s = 0;
    std::map<uint16_t, Lotto> arr;
    std::multimap<uint64_t, std::pair<int, uint16_t>> crediti; // quando, a chi, numero
    bool cr = false; std::pair<int, uint16_t> cr_ora;
    uint64_t ferma_fino = 0; bool rx = false;
  } mac[8];
  std::multimap<uint64_t, std::pair<int, uint16_t>> crediti_host;
  struct Cruda { int a, lotto, corsa, k, riga; bool ultima; };  // righe e crediti dati a mano, anche sbagliati (prove dirette)
  std::deque<Cruda> crude[8];
  bool guarda[8]{}; uint32_t ing_prima[8]{};
  std::deque<std::pair<int, uint16_t>> crudi_cr[8];

  Corsa(const Conf &c_, uint64_t seme) : c(c_), caso(seme * 7919 + 13), mem(9 * ((size_t)2048 << c_.a) + 4096, 0x4000000000ull, caso) {
    mem.t = c.t;
    Verilated::randReset(2); Verilated::randSeed((int)(seme % 2000000000) + 1);              // i registri senza `rst` partono a caso
    // le zone, in ordine a caso e con buchi: un indirizzo sbagliato si vede
    std::vector<int> o{0, 1, 2, 3, 4, 5, 6, 7, 8}; std::shuffle(o.begin(), o.end(), caso.g);
    h.n = h.tutte = c.n; h.a = c.a; h.pos0 = POS0; h.cadenza = c.cadenza;
    for (int i = 0; i < 9; i++) { uint64_t off = (uint64_t)o[i] * ((uint64_t)2048 << c.a); h.vir[i] = &mem.m[off]; h.fis[i] = mem.base + off; }
    for (auto &b : mem.m) b = (uint8_t)caso.g();                 // la memoria all'inizio è sporca
    h.p.ctx = this;
    h.p.leggi = [](void *t, int f, unsigned r) { return ((Corsa *)t)->reg(f, r, false, 0); };
    h.p.scrivi = [](void *t, int f, unsigned r, uint32_t v) { ((Corsa *)t)->reg(f, r, true, v); };
    h.p.aspetta_us = [](void *t, unsigned us) { for (unsigned i = 0; i < us * 4; i++) ((Corsa *)t)->passo(); };   // 4 cicli per µs: 1 ms = 4.000
    for (int f = 0; f < c.n; f++) { x.emplace_back(new Modulo); x[f]->rst = 1; x[f]->rx_pronto = 1; }
    for (int i = 0; i < 5; i++) passo();
    for (auto &m : x) m->rst = 0;
    passo();
  }
  ~Corsa() { for (auto &m : x) m->final(); }
  void male(const std::string &s) { if (male_s.empty()) male_s = "ciclo " + std::to_string(mem.ciclo) + ": " + s; }
  bool rotta() const { return !male_s.empty() || mem.errori; }
  std::string perche() const { return male_s.empty() ? mem.primo : mem.errori ? male_s + " | " + mem.primo : male_s; }

  uint32_t reg(int f, unsigned r, bool we, uint32_t v) {
    x[f]->c_req = 1; x[f]->c_we = we; x[f]->c_addr = r; x[f]->c_wd = v;
    passo(); x[f]->c_req = 0;
    return x[f]->c_rd;
  }

  void nuovi_canali() {                                         // macchine appena caricate: tutti i crediti, niente in viaggio
    can.clear();
    for (int i = 0; i < 9; i++) { arrivo[i].clear(); parte[i].clear(); for (auto &y : attesi[i]) y.clear(); }
    for (auto &m : mac) m = Macchina{};
    crediti_host.clear();
    for (int s = 0; s < 9; s++) for (int d = 0; d < 9; d++) {
      bool vs = s < c.n || s == H, vd = d < c.n || d == H;
      if (!vs || !vd || (s == d && (s == H || !c.stessa))) continue;
      int nc = s == d ? 1 : (int)caso.fra(1, c.canali);
      for (int i = 0; i < nc; i++) {
        Canale k{s, d, 0, 0, (int)caso.fra(1, c.q), 0, (int)caso.fra(0, c.lotti)};
        do k.ld = (uint16_t)caso.g(); while (arrivo[d].count(k.ld));
        do k.ls = (uint16_t)caso.g(); while (parte[s].count(k.ls));
        k.cred = k.q; arrivo[d][k.ld] = parte[s][k.ls] = (int)can.size(); can.push_back(k);
      }
    }
  }
  int scegli_canale(int s) {
    std::vector<int> v;
    for (size_t i = 0; i < can.size(); i++) if (can[i].s == s && can[i].cred && can[i].rimasti) v.push_back((int)i);
    return v.empty() ? -1 : v[caso(v.size())];
  }
  Lotto fai_lotto(int i) {
    Lotto l; l.can = i; l.corsa = (uint16_t)caso.g(); l.k = (uint32_t)caso.g();
    l.righe = can[i].righe ? can[i].righe : can[i].s == can[i].d ? 1 : (int)(caso.su(1, 8) ? c.righe : caso.fra(1, c.righe));
    l.d.resize(l.righe * 16); for (auto &w : l.d) w = (uint32_t)caso.g();
    can[i].cred--; can[i].rimasti--;
    return l;
  }
  void arrivato(int d, Lotto &l, uint16_t num) {
    auto a = arrivo[d].find(num);
    if (a == arrivo[d].end()) return male("lotto sconosciuto " + std::to_string(num) + " a " + std::to_string(d));
    Canale &k = can[a->second]; auto &q = attesi[k.s][d];
    std::ostringstream o; o << "da " << k.s << " a " << d << ": ";
    if (q.empty()) return male(o.str() + "lotto mai mandato, o arrivato due volte");
    Lotto &e = q.front();
    if (e.can != a->second || e.corsa != l.corsa || e.k != l.k || e.righe != l.righe) return male(o.str() + "lotto fuori ordine o testata sbagliata");
    if (e.d != l.d) return male(o.str() + "dati sbagliati");
    q.pop_front(); lotti_ok++; righe_ok += l.righe; moto = k.arrivo = mem.ciclo;
    uint64_t t = mem.ciclo + 1 + c.attesa_min + caso(c.attesa_credito + 1);
    (d == H ? crediti_host : mac[d].crediti).emplace(t, std::make_pair(k.s, k.ls));
  }
  void credito(int s, uint16_t num) {
    auto a = parte[s].find(num);
    if (a == parte[s].end()) return male("credito sconosciuto a " + std::to_string(s));
    Canale &k = can[a->second];
    if (++k.cred > k.q) male("un credito di troppo a " + std::to_string(s));
    crediti_ok++; moto = mem.ciclo; ritardo_credito[s] = std::max(ritardo_credito[s], mem.ciclo - k.arrivo);
  }

  void guida(int f) {
    Macchina &m = mac[f]; Modulo *v = x[f].get();
    v->rx_pronto = 1;
    if (!crude[f].empty() || !crudi_cr[f].empty()) {
      v->tx_v = !crude[f].empty(); v->cr_v = !crudi_cr[f].empty();
      if (v->tx_v) { const Cruda &z = crude[f].front(); v->tx_a = z.a; v->tx_lotto = z.lotto; v->tx_corsa = z.corsa; v->tx_k = z.k; v->tx_riga = z.riga; v->tx_ultima = z.ultima; }
      if (v->cr_v) { v->cr_a = crudi_cr[f].front().first; v->cr_lotto = crudi_cr[f].front().second; }
      return;
    }
    if (!m.tx && traffico && !caso.su(c.buchi, 8)) {
      int i = scegli_canale(f);
      if (i >= 0) { m.l = fai_lotto(i); m.riga = 0; m.tx = true; }
    }
    v->tx_v = m.tx && (v->tx_v || !caso.su(c.buchi, 8));        // una volta alto resta alto fino a tx_pronto
    if (m.tx) {
      Canale &k = can[m.l.can];
      v->tx_a = k.d == H ? 255 : k.d; v->tx_lotto = k.ld; v->tx_corsa = m.l.corsa; v->tx_k = m.l.k; v->tx_riga = m.riga;
      v->tx_ultima = m.riga + 1 == m.l.righe; memcpy(&v->tx_d, &m.l.d[m.riga * 16], 64);
    }
    if (!m.cr && !m.crediti.empty() && m.crediti.begin()->first <= mem.ciclo) { m.cr = true; m.cr_ora = m.crediti.begin()->second; m.crediti.erase(m.crediti.begin()); }
    v->cr_v = m.cr;
    if (m.cr) { v->cr_a = m.cr_ora.first == H ? 255 : m.cr_ora.first; v->cr_lotto = m.cr_ora.second; }
    if (m.ferma_fino <= mem.ciclo && caso.su(c.rx_ferma, 256)) m.ferma_fino = mem.ciclo + caso.fra(1, c.rx_lunga);
    v->rx_pronto = m.ferma_fino <= mem.ciclo;
  }
  void campiona(int f) {
    Macchina &m = mac[f]; Modulo *v = x[f].get();
    if (v->rst) return;
    if (!mem.acceso && (v->tx_pronto || v->cr_pronto || v->rx_v || v->cred_v)) male("da spento la FPGA " + std::to_string(f) + " parla con la macchina");
    if (!crude[f].empty() || !crudi_cr[f].empty()) {
      if (v->tx_v && v->tx_pronto) crude[f].pop_front();
      if (v->cr_v && v->cr_pronto) crudi_cr[f].pop_front();
    } else if (v->tx_v && v->tx_pronto) {
      if (m.riga == 0) { const Canale &k = can[m.l.can]; attesi[k.s][k.d].push_back(m.l); if (k.s != k.d) tot_mess++; }
      if (can[m.l.can].s != can[m.l.can].d) tot_righe++;
      moto = mem.ciclo; if (!prima_tx) prima_tx = mem.ciclo; ultima_tx = mem.ciclo;
      if (++m.riga == m.l.righe) m.tx = false;
    }
    if (m.cr && v->cr_v && v->cr_pronto && crudi_cr[f].empty()) m.cr = false;
    if (v->rx_v && v->rx_pronto) {
      if (!prima_rx) prima_rx = mem.ciclo;
      ultima_rx = mem.ciclo;
      Lotto &l = m.arr[v->rx_lotto];
      if (v->rx_riga == 0) { if (!l.d.empty()) male("lotto ricominciato a metà"); l.corsa = v->rx_corsa; l.k = v->rx_k; l.righe = 0; }
      if (v->rx_riga != l.righe || l.corsa != v->rx_corsa || l.k != v->rx_k) male("righe non in ordine in arrivo a " + std::to_string(f));
      l.righe++; l.d.resize(l.righe * 16); memcpy(&l.d[(l.righe - 1) * 16], &v->rx_d, 64);
      if (v->rx_ultima) { Lotto z = std::move(l); m.arr.erase(v->rx_lotto); arrivato(f, z, v->rx_lotto); }
    }
    if (v->cred_v) credito(f, v->cred_lotto);
  }
  void passo() {
    mem.avanza();
    for (size_t f = 0; f < x.size(); f++) {
      Modulo *v = x[f].get();
      v->clk = 0; mem.guida((int)f, v); guida((int)f); v->eval();
      if (!v->rst) mem.campiona((int)f, v);
      campiona((int)f);
      if (!v->c_req) { v->c_req = 1; v->c_we = 0; v->c_addr = FNXS_R_STATO; guarda[f] = true; }    // lo stato si guarda a ogni ciclo libero
    }
    for (size_t f = 0; f < x.size(); f++) {
      Modulo *v = x[f].get(); bool ing = v->tx_v || v->cr_v;
      v->clk = 1; v->eval();
      ing_prima[f] = ing_prima[f] << 1 | ing;
      bool letto = guarda[f] && !v->rst; mem.stato((int)f, v, letto ? v->c_rd : 0, ing_prima[f] & 7, letto);
      if (guarda[f]) { guarda[f] = false; v->c_req = 0; }
    }
  }
  void host() {                                                 // un giro del programma host
    if (mem.ciclo < host_prossimo) return;
    host_prossimo = mem.ciclo + caso.fra(1, c.host_ogni);
    if (c.host_pausa && caso.su(1, 200)) host_prossimo += caso(c.host_pausa);
    for (int f = 0; f < c.n; f++) {
      static thread_local fnxs_lotto l;
      for (int i = 0; i < 4 && fnxs_ricevi(&h, f, &l); i++) {
        Lotto z; z.corsa = l.corsa; z.k = l.k; z.righe = l.righe; z.d.resize(l.righe * 16); memcpy(z.d.data(), l.d, l.righe * 64);
        righe_a_host += l.righe; arrivato(H, z, l.lotto);
      }
      uint16_t n; while (fnxs_credito(&h, f, &n)) credito(H, n);
    }
    if (traffico) for (int j = 0; j < 4; j++) {
      int i = scegli_canale(H);
      if (i < 0) break;
      Canale prima = can[i]; Lotto l = fai_lotto(i);
      if (fnxs_manda(&h, prima.d, prima.ld, l.corsa, l.k, l.righe, l.d.data()) == 1) { attesi[H][prima.d].push_back(l); moto = mem.ciclo; righe_da_host += l.righe; }
      else can[i] = prima;
    }
    while (!crediti_host.empty() && crediti_host.begin()->first <= mem.ciclo) {
      fnxs_rendi(&h, crediti_host.begin()->second.first, crediti_host.begin()->second.second); crediti_host.erase(crediti_host.begin());
    }
    fnxs_gira(&h);
    if (h.errore) male("errore dell'host " + std::to_string(h.errore));
    for (int f = 0; f < c.n; f++) {
      uint64_t v; memcpy(&v, h.vir[f] + fnxs_off_camp(h.a) + 8 * f, 8);
      if (v >> 48 == h.sessione) mem.campanello_host(f, v);
    }
  }

  bool accendi() {
    mem.disponi(c.n, c.a, POS0, h.fis);
    tot_mess = tot_righe = righe_a_host = righe_da_host = 0;
    mem.acceso = true;
    if (fnxs_accendi(&h)) { male("accensione non riuscita"); return false; }
    return true;
  }
  void spegni() {
    if (fnxs_spegni(&h)) male("fermo non arriva");
    mem.acceso = false;
    for (int f = 0; f < c.n; f++) if (!mem.vuota(f)) male("fermo con qualcosa in volo");
    if (!mem.in_arrivo.empty()) male("banco: una scrittura si vede dopo 1 ms");
  }
  bool finito() {
    for (auto &k : can) if (k.rimasti || k.cred != k.q) return false;
    for (auto &a : attesi) for (auto &b : a) if (!b.empty()) return false;
    return true;
  }
  // gira finché è tutto arrivato, o fino a `basta` cicli
  void gira(uint64_t basta = ~0ull) {
    uint64_t fine = mem.ciclo + basta; if (fine < basta) fine = ~0ull;
    moto = mem.ciclo;
    while (!rotta() && mem.ciclo < fine && !finito()) {
      passo(); host();
      if (mem.ciclo - moto > 300000) {
        std::ostringstream o; o << "bloccata:";
        for (int s = 0; s < 9; s++) for (int d = 0; d < 9; d++) if (!attesi[s][d].empty()) o << " " << s << "->" << d << " " << attesi[s][d].size();
        male(o.str());
      }
    }
  }
  void controlla_fine() {                                       // tutto fermo: stato, errori e contatori
    if (rotta()) return;
    for (int i = 0; i < 3000; i++) { passo(); host(); }
    uint64_t mess = 0, buoni = 0, righe = 0, soli = 0, righe_r = 0;
    for (int f = 0; f < c.n; f++) {
      uint32_t st = reg(f, 3, false, 0), er = reg(f, 4, false, 0);
      if (st != 5) male("stato " + std::to_string(st) + " alla fine della FPGA " + std::to_string(f));
      if (er) male("errori " + std::to_string(er) + " alla fine della FPGA " + std::to_string(f));
      uint32_t k[8]; for (int i = 0; i < 8; i++) k[i] = reg(f, 16 + i, false, 0);
      mess += k[0]; righe += k[1]; soli += k[2]; buoni += k[4]; righe_r += k[5]; riletture += k[6];
      if (mac[f].arr.size()) male("lotto a metà alla fine");
    }
    if (mess - soli != tot_mess || righe != tot_righe) male("contatori: messaggi o righe mandate non tornano");
    if (buoni != mess - h.messaggi + h.mandati || righe_r != righe - righe_a_host + righe_da_host) male("contatori: messaggi o righe ricevute non tornano");
    // se le scritture si vedono in ordine, il campanello arriva sempre dopo le sue righe: niente da rileggere
    if (c.t.in_ordine && !c.t.pezzi && !rilegge_ok && riletture) male("riletture con la memoria in ordine");
    if (!fnxs_niente(&h)) male("l'host ha ancora crediti da ridare");
    // le testate rimaste negli anelli: quello che il contratto dice "0" è 0
    for (int z = 0; z < 9; z++) if (z < c.n || z == H) for (uint64_t r = 0; r < (uint64_t)8 << c.a; r++) {
      const uint8_t *t = h.vir[z] + 64 * r; uint32_t w0; memcpy(&w0, t, 4);
      if (w0 != (FNXS_SEGNO | (uint32_t)h.sessione << 16)) continue;
      bool zero = t[18] == 0 && t[19] == 0;
      for (int i = 24; i < 32; i++) zero &= t[i] == 0;
      for (int i = 32 + 2 * t[17]; i < 64; i++) zero &= t[i] == 0;
      for (int i = 8; i < 16; i++) zero &= t[16] || t[i] == 0;
      if (!zero) { male("testata con dei byte che dovevano essere 0"); return; }
    }
  }
};

// ------------------------------------------------------------------ le famiglie di prove a caso
static Conf conf_a_caso(const std::string &fam, uint64_t seme) {
  Caso r(seme * 104729 + std::hash<std::string>{}(fam) % 1000003);
  Conf c;
  c.n = (int)r.fra(1, 8); c.a = (int)r.fra(9, 11); if (r.su(1, 16)) c.a = (int)r.fra(12, 15);
  c.canali = (int)r.fra(1, 3); c.righe = (int)(r.su(1, 4) ? 255 : r.su(1, 2) ? 40 : 4); c.q = (int)r.fra(1, 4);
  c.lotti = c.righe > 100 ? 8 : 30;
  c.attesa_credito = r.su(1, 3) ? 3000 : r.su(1, 2) ? 200 : 0; c.buchi = (int)r(7);
  c.host_ogni = r.su(1, 2) ? 20 : 500; c.host_pausa = r.su(1, 3) ? 20000 : 0;
  c.t.lr0 = 5 + (uint32_t)r(50); c.t.lr1 = c.t.lr0 + (uint32_t)r(r.su(1, 3) ? 1500 : 300);
  c.t.v1 = (uint32_t)r(300); c.t.in_ordine = r.su(1, 2); c.t.mescola = r.su(3, 4); c.t.pezzi = r.su(1, 3);
  c.t.pronto = r.su(1, 3) ? 8 : (uint32_t)r.fra(1, 7);
  if (r.su(1, 3)) { c.t.banda_r = 0.79; c.t.banda_w = 0.894; }
  if (r.su(1, 4)) c.cadenza = (uint32_t)r.fra(1, 200) | (uint32_t)r(300) << 16;
  if (fam == "ordine") { c.t.in_ordine = false; c.t.pezzi = r.su(1, 2); c.t.v1 = (uint32_t)r.fra(500, 3000); c.lotti = 10; }
  if (fam == "lontane") {                  // riletture con risposte vecchie che arrivano dopo le nuove
    c.t.in_ordine = false; c.t.v1 = 3000; c.t.lr0 = 20; c.t.lr1 = 2000; c.righe = 20; c.a = 11; c.n = (int)r.fra(2, 4); c.lotti = 60; c.canali = 3; c.q = 4;
    c.attesa_credito = 0; c.buchi = 0; c.t.banda_r = c.t.banda_w = 1; c.t.pronto = 8; c.t.mescola = true; c.rx_ferma = 40; c.rx_lunga = 60;
  }
  if (fam == "rxpronto") { c.rx_ferma = (int)r.fra(5, 120); c.rx_lunga = (int)r.fra(1, 200); }
  if (fam == "pieno") {                    // anello di 512 righe, lotti lunghi, chi legge è lento
    c.a = 9; c.righe = 255; c.canali = 3; c.q = 4; c.lotti = 10; c.attesa_credito = 0; c.n = (int)r.fra(1, 4); c.host_ogni = 3000; c.host_pausa = 40000;
    c.rx_ferma = 100; c.rx_lunga = 100; c.t.pronto = 8;
  }
  if (fam == "mestesso") { c.n = (int)r.fra(1, 3); c.lotti = 40; c.canali = 1; }
  if (fam == "spegni") { c.riavvii = 3; c.n = (int)r.fra(1, 5); c.lotti = 40; c.host_pausa = 0; if (r.su(1, 2)) c.t.v1 = 3000; }
  c.t.aw_aspetta_w = r.su(1, 4); if (r.su(1, 8)) c.t.letture = r.fra(1, 8);
#define O(campo) c.campo = (decltype(c.campo))op(#campo, (double)c.campo)
  O(n); O(a); O(canali); O(lotti); O(righe); O(q); O(attesa_credito); O(buchi); O(rx_ferma); O(host_ogni); O(host_pausa); O(cadenza);
  O(t.lr0); O(t.lr1); O(t.v1); O(t.in_ordine); O(t.pezzi); O(t.mescola); O(t.pronto); O(t.banda_r); O(t.banda_w);
#undef O
  return c;
}

struct Esito { bool bene; std::string perche; uint64_t cicli, lotti, crediti, riletture; };

static Esito corsa_a_caso(const std::string &fam, uint64_t seme) {
  Conf c = conf_a_caso(fam, seme);
  Corsa k(c, seme);
  k.spegni(); k.nuovi_canali();
  if (k.accendi()) {
    if (fam == "mestesso") {               // il bit `attivo` di sé stessi acceso a mano, da spento: non deve cambiare niente
      for (int f = 0; f < c.n; f++) k.reg(f, 2, true, 0);
      k.spegni();
      for (int f = 0; f < c.n; f++) { k.reg(f, 32 + 8 * f + 6, true, 1); fnxs_reg64(&k.h, f, 32 + 8 * f + 4, k.h.fis[f] + fnxs_off_camp(c.a)); }
      k.mem.acceso = true;
      for (int f = 0; f < c.n; f++) k.reg(f, 2, true, 1);
    }
    k.traffico = true;
    for (int i = 0; i < c.riavvii && !k.rotta(); i++) {
      k.gira(k.caso.fra(100, 20000));
      k.traffico = false;
      k.spegni();
      if (k.caso.su(1, 2)) {               // AFI ricaricata: i registri ripartono da 0 e la sessione si ripete
        for (auto &v : k.x) v->rst = 1;
        k.passo(); k.passo();
        for (auto &v : k.x) v->rst = 0;
        k.passo();                         // `fermo` torna alto un ciclo dopo `rst`: qui l'host legge senza ritardo, sulla scheda no
      }
      if (k.caso.su(1, 2)) { fnxs_host z = k.h; memset(&k.h, 0, sizeof k.h); k.h.p = z.p; k.h.n = z.n; k.h.tutte = z.tutte; k.h.a = z.a; k.h.pos0 = z.pos0; k.h.cadenza = z.cadenza;
        memcpy(k.h.vir, z.vir, sizeof z.vir); memcpy(k.h.fis, z.fis, sizeof z.fis); }     // un programma host nuovo
      k.nuovi_canali();                    // rst e caricamento dei core
      if (!k.accendi()) break;
      k.traffico = true;
    }
    k.gira();
    k.controlla_fine();
  }
  return {!k.rotta(), k.perche(), k.mem.ciclo, k.lotti_ok, k.crediti_ok, k.riletture};
}

#include "durata.h"
#include "dirette.h"

int main(int argc, char **argv) {
  if (argc == 6 && !strcmp(argv[1], "durata")) return durata(atof(argv[2]), atoi(argv[3]), argv[4], atoi(argv[5]));
  if (argc < 4) { fprintf(stderr, "uso: banco <famiglia> <primo seme> <quanti> [parola=valore ...]\n"); return 2; }
  for (int i = 4; i < argc; i++) { std::string s = argv[i]; size_t p = s.find('='); if (p == std::string::npos) return 2; opz[s.substr(0, p)] = atof(s.c_str() + p + 1); }
  std::string fam = argv[1]; uint64_t s0 = strtoull(argv[2], nullptr, 0), n = strtoull(argv[3], nullptr, 0), male = 0, cicli = 0, lotti = 0, crediti = 0, ril = 0;
  for (uint64_t s = s0; s < s0 + n; s++) {
    Esito e = fam == "dirette" ? diretta((int)s) : corsa_a_caso(fam, s);
    if (!e.bene) { male++; printf("MALE %s %lu: %s\n", fam.c_str(), (unsigned long)s, e.perche.c_str()); fflush(stdout); }
    cicli += e.cicli; lotti += e.lotti; crediti += e.crediti; ril += e.riletture;
  }
  printf("%s %lu-%lu: %lu corse, %lu male, %lu cicli, %lu lotti, %lu crediti, %lu riletture\n", fam.c_str(), (unsigned long)s0, (unsigned long)(s0 + n - 1),
         (unsigned long)n, (unsigned long)male, (unsigned long)cicli, (unsigned long)lotti, (unsigned long)crediti, (unsigned long)ril);
  return male != 0;
}
