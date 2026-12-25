#include "Vt.h"
#include <cstdio>
int main(){Vt t; t.clk=0;t.d=0x55;t.eval();t.clk=1;t.eval();printf("m0=%02x m1=%02x m7=%02x\n",t.o0,t.o1,t.o7);}
