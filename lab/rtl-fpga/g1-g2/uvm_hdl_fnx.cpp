// U3 (PIANO-v4, phase 5): the uvm_hdl_* functions of UVM for a chip that the engine runs, in the place of uvm_hdl.c. Only
// svdpi.h. A bench reads and writes the registers of the chip by name, as with the chip in the simulator; what cannot be done
// gives a UVM_ERROR and returns 0, never a wrong value. `force` and `release` stop the simulation.
// Compile it with uvm_dpi_fnx.cpp (the rest of UVM's C code) and fnx_uvm.sv, which tells how long the bench's buffer is.
#include "guscio_comune.h"

#include <cstdio>

// UVM exports it (uvm_dpi.svh); weak, so a bench without UVM links too and the message goes to the output
extern "C" void m__uvm_report_dpi(int severity, const char *id, const char *message, int verbosity, const char *file, int line)
    __attribute__((weak));

namespace {

int g_limit = 0;                        // $bits(uvm_hdl_data_t), from fnx_uvm.sv
struct Linked { Linked() { fnxg_hdl_linked(); } } g_linked;

void report(const char *what, const char *why) {
    char text[2048];
    snprintf(text, sizeof text, "%s: %s", what, why);
    if (m__uvm_report_dpi) m__uvm_report_dpi(2, "FNX/HDL", text, 0, "uvm_hdl_fnx.cpp", 0);      // UVM_ERROR, UVM_NONE
    else printf("FNX/HDL %s\n", text);
}

int go(int what, const char *name, const char *path, svLogicVecVal *value) {
    const char *why = "";
    if (!g_limit && what != FNXG_CHECK) why = "fnx_uvm.sv is not in the build: the size of the bench's values is not known";
    else if (fnxg_hdl(what, path, value, g_limit, &why)) return 1;
    if (what != FNXG_CHECK) report(name, why);
    return 0;
}

}  // namespace

extern "C" {
int fnx_uvm_width(int bits) { return g_limit = bits; }
int uvm_hdl_check_path(const char *path) { return go(FNXG_CHECK, "uvm_hdl_check_path", path, nullptr); }
int uvm_hdl_read(const char *path, svLogicVecVal *value) { return go(FNXG_READ, "uvm_hdl_read", path, value); }
int uvm_hdl_deposit(const char *path, const svLogicVecVal *value) {
    return go(FNXG_DEPOSIT, "uvm_hdl_deposit", path, const_cast<svLogicVecVal *>(value));
}
int uvm_hdl_force(const char *path, const svLogicVecVal *) { return go(FNXG_FORCE, "uvm_hdl_force", path, nullptr); }
int uvm_hdl_release(const char *path) { return go(FNXG_RELEASE, "uvm_hdl_release", path, nullptr); }
int uvm_hdl_release_and_read(const char *path, svLogicVecVal *) {
    return go(FNXG_RELEASE, "uvm_hdl_release_and_read", path, nullptr);
}
}
