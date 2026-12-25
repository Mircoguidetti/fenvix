#include "Vtop.h"
#include "verilated.h"
#include <cstdio>
int main(){VerilatedContext c; Vtop t{&c}; t.clk=0;t.c=0;t.a=0;t.b=0;t.eval(); printf("o after initial = %02x\n",t.o); return 0;}
