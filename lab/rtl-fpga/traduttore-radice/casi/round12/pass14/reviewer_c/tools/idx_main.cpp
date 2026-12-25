#include "Vtop.h"
#include "verilated.h"
#include <cstdio>
int main(int n,char**v){int ad=atoi(v[1]),look=atoi(v[2]);VerilatedContext c; Vtop t{&c}; t.clk=0;t.c=1;t.a=ad;t.b=0xF0|look;t.eval();t.clk=1;t.eval();t.eval();printf("after a write of %02x at a=%d, m[%d]=%02x\n",0xF0|look,ad,look,t.o);}
