#include "Vt.h"
#include <cstdio>
int main(){ Vt t; t.clk=0; t.a=6; t.eval(); for(int i=0;i<3;i++){ t.clk=1; t.eval(); printf(" y=%d z=%d",t.y,t.z); t.clk=0; t.eval(); } printf("\n"); }
