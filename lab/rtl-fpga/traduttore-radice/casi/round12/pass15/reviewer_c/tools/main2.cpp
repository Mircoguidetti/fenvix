// all inputs 0, first evaluation, then 2 clock periods with en=0 a=0 b=0
#ifdef NOB
#define B
#else
#define B t.b=0
#endif
#include "Vt.h"
#include "verilated.h"
#include <cstdio>
int main(){VerilatedContext c; Vt t{&c}; t.clk=0;t.en=0;t.a=0;B;t.eval(); printf("o=%02x",t.o); for(int i=0;i<4;i++){t.clk=!t.clk;t.eval();printf(" %02x",t.o);} printf("\n"); return 0;}
