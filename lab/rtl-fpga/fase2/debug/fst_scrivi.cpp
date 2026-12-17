// T10 (DEBUG-A.md §2 punto 3): interfaccia C minima sopra lo scrittore FST di Verilator (fstcpp, usato così com'è),
// chiamata da debug_a.py con ctypes. Un valore si passa come stringa di '0'/'1', bit più alto per primo.
#include "fstcpp/fstcpp_writer.h"
#include <cstdint>
#include <cstring>

extern "C" {
void* fnx_fst_apri(const char* nome) {
    auto* w = new fst::Writer();
    w->open(fst::make_string_view_pair(nome));
    w->setTimecale(-9);   // 10^-9 s = 1 ns, come il $timescale della nostra VCD
    w->setWriter(fst::make_string_view_pair("fenvix debug_a.py"));
    return w;
}
void fnx_fst_scope(void* h, const char* nome) {
    static_cast<fst::Writer*>(h)->setScope(fst::Hierarchy::ScopeType::VCD_MODULE, fst::make_string_view_pair(nome),
                                           fst::make_string_view_pair(""));
}
void fnx_fst_upscope(void* h) { static_cast<fst::Writer*>(h)->upscope(); }
uint32_t fnx_fst_var(void* h, const char* nome, uint32_t larghezza, int direzione) {
    return static_cast<fst::Writer*>(h)->createVar(fst::Hierarchy::VarType::VCD_REG,
                                                   static_cast<fst::Hierarchy::VarDirection>(direzione), larghezza,
                                                   fst::make_string_view_pair(nome), 0);
}
void fnx_fst_tempo(void* h, uint64_t t) { static_cast<fst::Writer*>(h)->emitTimeChange(t); }
void fnx_fst_valore(void* h, uint32_t var, const char* bit) {
    static_cast<fst::Writer*>(h)->emitValueChange(var, bit);
}
void fnx_fst_chiudi(void* h) {
    auto* w = static_cast<fst::Writer*>(h);
    w->close();
    delete w;
}
}
