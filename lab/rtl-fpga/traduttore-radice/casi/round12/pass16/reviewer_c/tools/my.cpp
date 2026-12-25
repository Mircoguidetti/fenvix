#include "Vt.h"
#include <cstdio>
int main(){auto*t=new Vt;t->a=0;for(int d:{0,1,0,7}){t->d=d;t->eval();printf("d=%02x o=%02x  ",d,t->o);}puts("");}
