#include "Vt.h"
#include <cstdio>
int main(){ Vt t; t.clk=0; t.a=1; t.eval(); printf("y=%d;", t.y); for(int i=0;i<3;i++){ t.clk=1; t.eval(); printf(" %d",t.y); t.clk=0; t.eval(); } printf("\n"); }
