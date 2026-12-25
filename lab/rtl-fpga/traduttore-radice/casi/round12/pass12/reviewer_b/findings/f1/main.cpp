#include "Vlockstep.h"
#include <cstdio>
int main() { Vlockstep v; v.clk = 0; v.a = 9; v.lim = 3; v.n = 16; v.k = 2; v.eval(); printf("m0=%08x m1=%08x\n", v.m0, v.m1); }
