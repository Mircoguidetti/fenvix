#include "svdpi.h"
#include <cstring>
#include <cstdio>
static svLogicVecVal store[32];
extern "C" int uvm_hdl_check_path(const char*p){return !strcmp(p,"dut.r");}
extern "C" int uvm_hdl_read(const char*p, svLogicVecVal*v){if(strcmp(p,"dut.r"))return 0; memcpy(v,store,sizeof store);return 1;}
extern "C" int uvm_hdl_deposit(const char*p, const svLogicVecVal*v){if(strcmp(p,"dut.r"))return 0; memcpy(store,v,sizeof store);return 1;}
extern "C" int uvm_hdl_force(const char*p, const svLogicVecVal*){printf("force stopped %s\n",p);return 0;}
extern "C" int uvm_hdl_release(const char*p){return 0;}
extern "C" int uvm_hdl_release_and_read(const char*p, svLogicVecVal*){return 0;}
