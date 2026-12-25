#include "Vt.h"
#include <cstdio>
int main(){auto*t=new Vt;t->a=0;t->d=0;t->clk=0;t->eval();for(int i=0;i<4;i++){t->a=i*77;t->clk=0;t->eval();t->clk=1;t->eval();printf("%02x ",t->o);}puts("");}
