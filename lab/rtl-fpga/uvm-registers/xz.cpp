// Verilator has no X and Z: a value with some, as another simulator would give it
#include "svdpi.h"
extern "C" int uvm_hdl_deposit(const char *path, const svLogicVecVal *value);
extern "C" int deposit_xz(const char *path, int a, int b) {
    svLogicVecVal v[32] = {};
    v[0].aval = (uint32_t)a;
    v[0].bval = (uint32_t)b;
    return uvm_hdl_deposit(path, v);
}
