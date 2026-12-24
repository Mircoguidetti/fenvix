#include "Vc1.h"
#include "verilated.h"
#include <cstdio>
int main(int c,char**v){ VerilatedContext ctx; ctx.commandArgs(c,v); Vc1 t{&ctx}; t.clk=0; t.d=3; t.eval(); printf("q %d one %d\n",t.q,t.one);
 for(int i=0;i<4;i++){ t.d=i*5+1; t.clk=0; t.eval(); t.clk=1; t.eval(); printf("q %d one %d\n",t.q,t.one); if(ctx.gotFinish()) break; } t.final(); }
