// Piattaforma finta della fase 3a: il generatore PCIM di AWS (cl_tst.sv, non modificato) in Verilator, con attorno
// una memoria host finta (risposte di scrittura e lettura con latenza scelta), il bus OCL come lo guida cl_ocl_slv.sv
// (un impulso di cfg_wr/cfg_rd, poi si aspetta tst_cfg_ack), e BAR4, DMA e contatori della shell finti.
// I tempi di BAR4 e DMA sono finti: servono solo a provare che misura.c funziona, non danno numeri.
//
// Variabili d'ambiente (tutte facoltative):
//   FNX_LR      cicli fra la lettura accettata e il primo dato (predefinito 200, almeno 1)
//   FNX_LW      cicli fra l'ultimo dato di scrittura e la conferma bresp (predefinito 200, almeno 1)
//   FNX_PA      indirizzo fisico del buffer (predefinito 0x400000000, allineato a 2 MiB); 0 = guasto "indirizzo 0"
//   FNX_GUASTO  nessuno | bit (un bit cambiato nei dati letti) | slverr (bus master spento: SLVERR, niente dati)
//               | perdi (le scritture non arrivano in memoria) | hbm (memoria della scheda non pronta)
//               | muta (la memoria non risponde mai)
//   FNX_OCL_CICLI  cicli in più per ogni accesso OCL (predefinito 0)
//   FNX_TRACCIA    se 1, stampa su stderr ogni AW/AR (indirizzo, beat)
#include "Vcl_tst.h"
#include "verilated.h"
#include "../misura/piattaforma.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <string>
#include <vector>

namespace {
Vcl_tst *m;
uint64_t ciclo = 0;
uint64_t LR = 200, LW = 200, PA = 0x400000000ull, OCL_CICLI = 0;
std::string guasto = "nessuno";
bool traccia = false;
bool sde = false; uint32_t ctl_sde = 0;      // FNX_FINTA_SDE=1: come cl_sde.sv (generatore a 0x1100, r. 1089-1113)
bool atg_acceso() { return !sde || (ctl_sde & 0x8); }
std::vector<uint8_t> mem(BUFFER_BYTE), scheda(1u << 20);
struct metriche met;

struct Scrittura { uint64_t ind; unsigned beat, fatti; uint32_t id; };
struct Conferma { uint64_t pronta; uint32_t id; };
struct Lettura { uint64_t pronta; uint64_t ind; unsigned beat, fatti; uint32_t id; std::vector<uint8_t> dati; };
std::deque<Scrittura> aw;
std::deque<Conferma> b;
std::deque<Lettura> r;

uint64_t uenv(const char *n, uint64_t d) { const char *s = getenv(n); return s ? strtoull(s, nullptr, 0) : d; }

bool dentro(uint64_t ind, size_t n) { return ind >= PA && ind + n <= PA + BUFFER_BYTE; }

// Uscite del banco verso il generatore, calcolate prima del fronte di salita
void guida() {
  // awready sempre alto: il generatore non regge un awready basso; in modo cl_sde i ready passano solo con
  // cfg_atg_en (cl_sde.sv r. 1094, 1101): senza, il generatore resta fermo
  m->awready = atg_acceso(); m->wready = atg_acceso();
  m->arready = atg_acceso();
  bool muta = guasto == "muta";
  if (!muta && !b.empty() && b.front().pronta <= ciclo) {
    m->bvalid = 1; m->bid = b.front().id; m->bresp = guasto == "slverr" ? 2 : 0;
  } else m->bvalid = 0;
  if (!muta && !r.empty() && r.front().pronta <= ciclo) {
    Lettura &l = r.front();
    m->rvalid = 1; m->rid = l.id; m->rresp = guasto == "slverr" ? 2 : 0;
    m->rlast = (l.fatti + 1 == l.beat);
    for (int w = 0; w < 16; w++) {
      uint32_t v; memcpy(&v, &l.dati[l.fatti * 64 + w * 4], 4);
      m->rdata[w] = v;
    }
  } else { m->rvalid = 0; m->rlast = 0; }
  m->buser = 0; m->ruser = 0;
}

// Un ciclo di clock: campiona i segnali del generatore al fronte, poi fa salire il clock
void passo() {
  m->clk = 0; guida(); m->eval();
  // strette di mano viste a questo fronte
  bool aw_ok = m->awvalid && m->awready, w_ok = m->wvalid && m->wready, ar_ok = m->arvalid && m->arready;
  bool b_ok = m->bvalid && m->bready, r_ok = m->rvalid && m->rready;
  if (aw_ok) {
    aw.push_back({m->awaddr, (unsigned)m->awlen + 1, 0, (uint32_t)m->awid});
    met.pcim_scritture++;
    if (traccia) fprintf(stderr, "AW %lu ind 0x%lx beat %u\n", (unsigned long)ciclo, (unsigned long)m->awaddr, (unsigned)m->awlen + 1);
    if (!dentro(m->awaddr, ((size_t)m->awlen + 1) * 64)) met.errori_intervallo++;
  }
  if (w_ok) {
    if (aw.empty()) { fprintf(stderr, "BANCO: dato di scrittura senza indirizzo\n"); met.errori_protocollo++; }
    else {
      Scrittura &s = aw.front();
      uint64_t ind = s.ind + (uint64_t)s.fatti * 64;
      if (guasto != "slverr" && guasto != "perdi" && dentro(ind, 64))
        for (int w = 0; w < 16; w++) {
          uint32_t v = m->wdata[w];
          for (int k = 0; k < 4; k++)
            if ((m->wstrb >> (w * 4 + k)) & 1) mem[ind - PA + w * 4 + k] = (uint8_t)(v >> (8 * k));
        }
      s.fatti++;
      if (m->wlast != (s.fatti == s.beat)) { fprintf(stderr, "BANCO: wlast sbagliato\n"); met.errori_protocollo++; }
      if (s.fatti == s.beat) { b.push_back({ciclo + LW, s.id}); aw.pop_front(); }
    }
  }
  if (ar_ok) {
    Lettura l{ciclo + LR, m->araddr, (unsigned)m->arlen + 1, 0, (uint32_t)m->arid, {}};
    l.dati.assign((size_t)l.beat * 64, 0);
    met.pcim_letture++;
    if (traccia) fprintf(stderr, "AR %lu ind 0x%lx beat %u gia_in_volo %zu\n", (unsigned long)ciclo, (unsigned long)m->araddr, l.beat, r.size());
    if (!dentro(l.ind, l.dati.size())) met.errori_intervallo++;
    else if (guasto != "slverr") memcpy(l.dati.data(), &mem[l.ind - PA], l.dati.size());   // fotografia: vede le scritture già arrivate (ordine PCIe)
    if (guasto == "bit") l.dati[3] ^= 0x10;
    if (!r.empty() && r.back().pronta + r.back().beat > l.pronta) l.pronta = r.back().pronta + r.back().beat;  // risposte in fila
    r.push_back(std::move(l));
  }
  if (b_ok) b.pop_front();
  if (r_ok) { Lettura &l = r.front(); if (++l.fatti == l.beat) r.pop_front(); }
  if (guasto == "slverr" && (aw_ok || ar_ok)) met.errori_protocollo++;
  m->clk = 1; m->eval();
  ciclo++;
}

int ocl(bool scrivi, uint32_t off, uint32_t v, uint32_t *letto) {
  for (uint64_t i = 0; i < OCL_CICLI; i++) passo();
  if (sde) {                               // cl_sde: 0x2000 = cfg_ctl_reg[0]; generatore fra 0x1100 e 0x11ff
    if (off == 0x2000) { if (scrivi) ctl_sde = v; else if (letto) *letto = ctl_sde; return 0; }
    if (off < 0x1100 || off >= 0x1200) { if (letto) *letto = 0xdeadbeefu; return 0; }
    off -= 0x1100;
  } else if (off >= 0x100) {                      // fuori dal generatore PCIM: come cl_ocl_slv.sv
    if (letto) *letto = (off == 0x300) ? (guasto == "hbm" ? 0u : 0x6u) : 0xdeadbeefu;  // 0x300: HBM pronta (bit 2:1)
    return 0;
  }
  m->cfg_addr = off; m->cfg_wdata = v; m->cfg_wr = scrivi; m->cfg_rd = !scrivi;
  passo();
  m->cfg_wr = 0; m->cfg_rd = 0;
  for (int i = 0; i < 1000; i++) {
    if (m->tst_cfg_ack) { if (letto) *letto = m->tst_cfg_rdata; passo(); return 0; }
    passo();
  }
  fprintf(stderr, "BANCO: nessun ack OCL a 0x%x\n", off);
  return 1;
}
}  // namespace

extern "C" {
int pf_apri(void) {
  LR = uenv("FNX_LR", 200); LW = uenv("FNX_LW", 200);
  if (LR < 1 || LW < 1) { fprintf(stderr, "BANCO: FNX_LR e FNX_LW almeno 1 (una risposta arriva al più presto al ciclo dopo)\n"); return 1; } PA = uenv("FNX_PA", 0x400000000ull);
  OCL_CICLI = uenv("FNX_OCL_CICLI", 0); sde = uenv("FNX_FINTA_SDE", 0) != 0; traccia = uenv("FNX_TRACCIA", 0) != 0;
  if (getenv("FNX_GUASTO")) guasto = getenv("FNX_GUASTO");
  if (PA % BUFFER_BYTE) { fprintf(stderr, "BANCO: FNX_PA non allineato a 2 MiB\n"); return 1; }
  m = new Vcl_tst;
  m->rst_n = 0; m->cfg_wr = 0; m->cfg_rd = 0;
  for (int i = 0; i < 20; i++) passo();
  m->rst_n = 1;
  for (int i = 0; i < 20; i++) passo();
  return 0;
}
void pf_chiudi(void) { if (m) { m->final(); delete m; m = nullptr; } }
const char *pf_nome(void) { return "finta (cl_tst.sv di AWS in Verilator, memoria host finta)"; }
int pf_ocl_scrivi(uint32_t off, uint32_t v) { return ocl(true, off, v, nullptr); }
int pf_ocl_leggi(uint32_t off, uint32_t *v) { return ocl(false, off, 0, v); }
int pf_bar4_scrivi(uint64_t off, const void *dati, size_t n) {
  if (guasto == "hbm") return 1;
  uint64_t o = off & (scheda.size() - 1);
  if (o + n > scheda.size()) return 1;
  memcpy(&scheda[o], dati, n);
  for (size_t i = 0; i < 25 + n / 64; i++) passo();      // tempo finto
  return 0;
}
int pf_bar4_leggi32(uint64_t off, uint32_t *v) {
  uint64_t o = off & (scheda.size() - 1);
  memcpy(v, &scheda[o], 4);
  for (int i = 0; i < 250; i++) passo();                 // tempo finto (1 µs)
  return 0;
}
// FNX_PA_SPOSTA: guasto "indirizzo fisico sbagliato ma non 0": il programma crede che il buffer sia altrove
int pf_buffer(volatile uint8_t **va, uint64_t *pa) { *va = mem.data(); *pa = PA + uenv("FNX_PA_SPOSTA", 0); return 0; }
int pf_dma(int verso, void *dati, size_t n, uint64_t off_scheda) {
  if (getenv("FNX_SENZA_DMA")) return 2;
  uint64_t o = off_scheda & (scheda.size() - 1);
  if (o + n > scheda.size()) return 1;
  if (verso == 0) memcpy(&scheda[o], dati, n); else memcpy(dati, &scheda[o], n);
  for (size_t i = 0; i < 2500 + n / 16; i++) passo();    // tempo finto
  return 0;
}
int pf_metriche(struct metriche *x) { *x = met; return 0; }
uint64_t pf_ns(void) { return ciclo * 4; }
void pf_rilassa(void) { for (int i = 0; i < 25; i++) passo(); }
}
