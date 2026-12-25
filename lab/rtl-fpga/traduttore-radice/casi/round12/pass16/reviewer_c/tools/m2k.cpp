#include "Vt.h"
#include <cstdio>
int main(){auto*t=new Vt;t->clk=0;t->eval();for(int d:{3,7,3,7}){t->d=d;t->clk=0;t->eval();t->clk=1;t->eval();printf("%02x ",t->o);}puts("");}
