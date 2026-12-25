#include "Vt.h"
#include <cstdio>
int main(){auto*t=new Vt;t->a=5;t->b=3;for(int i=0;i<3;i++){t->clk=0;t->eval();t->clk=1;t->eval();}printf("o=%08x\n",(unsigned)t->o);}
