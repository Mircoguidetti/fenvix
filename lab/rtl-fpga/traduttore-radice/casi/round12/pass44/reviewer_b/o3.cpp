#include "Vo3.h"
#include <cstdio>
int main(){Vo3 t; t.a=0; t.eval(); printf("y0=%d",t.y0); for(int i=0;i<4;i++){t.a=i&1;t.eval();printf(" %d",t.y0);} puts("");}
