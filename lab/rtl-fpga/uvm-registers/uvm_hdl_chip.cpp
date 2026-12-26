// UVM's own access by name for the chip in Verilator, without the rest of its C code. Compile with -I and UVM's `dpi` folder.
#include <cstdarg>
#include <cstdio>
#include <cstdlib>
extern "C" {
#include "uvm_dpi.h"
#include "uvm_common.c"
#include "uvm_hdl.c"
}
