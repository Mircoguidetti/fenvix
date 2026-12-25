#include "Vt.h"
#include <cstdio>
int main(){Vt t; t.clk=0;t.p=7;t.v=1;t.eval();t.clk=1;t.eval();printf("p=7 v=1: o=%04x\n",t.o);}
