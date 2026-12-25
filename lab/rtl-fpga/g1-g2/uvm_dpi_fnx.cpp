// The C code of UVM without uvm_hdl.c, whose functions are in uvm_hdl_fnx.cpp. Compile with -I and the `dpi` folder of the UVM
// that the bench uses (2017 and 2020.3.2 tried).
// uvm_svcmd_dpi.c is UVM's own and asks the simulator for the command line with VPI (Verilator: --vpi); ours uses only svdpi.h.
#include <cstdlib>
extern "C" {
#include "uvm_dpi.h"
#include "uvm_common.c"
#include "uvm_regex.cc"
#include "uvm_svcmd_dpi.c"
}
