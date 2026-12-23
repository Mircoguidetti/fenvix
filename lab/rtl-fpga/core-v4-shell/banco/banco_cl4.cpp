// Banco della CL con il core v4 (docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md §3): una sola CL (fnx_cl con dentro
// fnx4_per_cl.sv) sotto la shell finta della fase 3 (fase3/banco/piattaforma_cl.cpp, da fuori). Tutto il resto lo fa Python
// (cl4.py) con le funzioni dell'host in C della fase 3 (fnx_host.c): qui c'è solo il clock.
#include <memory>

#include "Vfnx_cl.h"
#include "fnx_host.h"
#include "piattaforma_cl.h"
#include "verilated.h"

namespace {
VerilatedContext ctx;
std::unique_ptr<Vfnx_cl> t;
Vfnx_cl *puntatore = nullptr;
void ciclo(void *, int) { t->clk = 0; t->eval(); t->clk = 1; t->eval(); }
void spegni() {                                             // la shell non chiede niente (randReset accende a caso anche gli ingressi)
    t->ocl_awvalid = t->ocl_wvalid = t->ocl_bready = t->ocl_arvalid = t->ocl_rready = 0;
    t->pcis_awvalid = t->pcis_wvalid = t->pcis_bready = t->pcis_arvalid = t->pcis_rready = 0;
}
}  // namespace

extern "C" {
void cl4_reset() { t->rst_n = 0; ciclo(nullptr, 0); ciclo(nullptr, 0); t->rst_n = 1; ciclo(nullptr, 0); }
// una CL nuova, con registri e memorie accesi a caso, dopo il reset. Torna l'esito di fnxh_apri.
int cl4_nuova(int seme, int bar4_spezza) {
    ctx.randReset(2);
    ctx.randSeed(seme);
    t.reset(new Vfnx_cl(&ctx));
    puntatore = t.get();
    spegni();
    cl4_reset();
    finta_collega(1, &puntatore, ciclo, nullptr);
    finta_opzioni((uint64_t)seme, bar4_spezza);
    return fnxh_apri(1);
}
void cl4_passa(long n) { while (n-- > 0) ciclo(nullptr, 0); }
const char *cl4_errore() { return finta_errore(); }
long cl4_protocollo() { return finta_statistiche().errori_protocollo; }
}
