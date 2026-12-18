#include "Vq.h"
#include "verilated.h"
#include <cstdio>
int main(int argc, char** argv) {
    VerilatedContext ctx; ctx.commandArgs(argc, argv); Vq top{&ctx};
    unsigned a; int k = 0; top.clk = 0; top.a = 0; top.eval();
    while (scanf("%u", &a) == 1) { top.a = a; top.eval(); top.clk = 1; top.eval();
        printf("%d %u %u\n", k, top.r_o, top.y_o); top.clk = 0; top.eval(); k++; }
    return 0; }
