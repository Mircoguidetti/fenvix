#include "Vn3.h"
#include <cstdio>
int main(){Vn3 t; t.a=0;t.b=0; t.eval(); printf("y0=%d",t.y[0]*10+t.y[1]); for(int i=0;i<4;i++){t.a=i&1;t.b=i>>1;t.eval();printf(" %d",t.y[0]*10+t.y[1]);} puts("");}
