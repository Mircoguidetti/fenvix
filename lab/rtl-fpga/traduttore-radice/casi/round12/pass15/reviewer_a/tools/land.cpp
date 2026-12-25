#include "Vt.h"
#include <cstdio>
int main(){for(int q=0;q<16;q++){Vt t;t.clk=0;t.d=0;t.q=q;t.p=0;t.eval();t.d=0x55;t.eval();t.clk=1;t.eval();printf("q=%d:",q);for(int p=0;p<8;p++){t.p=p;t.eval();if(t.o)printf(" %d(%x)",p,t.o);}printf("; ");}puts("");}
