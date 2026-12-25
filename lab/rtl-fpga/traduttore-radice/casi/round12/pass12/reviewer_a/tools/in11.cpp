#include "Vt.h"
#include <cstdio>
int main(){ Vt t; t.clk=0; t.d=1; t.eval(); printf("before the first edge q=%d;", t.q); for(int i=0;i<3;i++){ t.clk=1; t.eval(); printf(" q=%d y=%d",t.q,t.y); t.clk=0; t.eval(); } printf("\n"); }
