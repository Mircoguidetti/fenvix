#include "Vg.h"
#include "verilated.h"
#include <cstdio>
int main(int argc, char** argv) {
    VerilatedContext ctx; ctx.commandArgs(argc, argv);
    Vg top{&ctx};
    unsigned d, ar; int k = 0;
    top.clk = 0; top.arst = 0; top.d = 0; top.eval();
    while (scanf("%u %u", &ar, &d) == 2) {
        top.arst = ar; top.d = d; top.eval();
        top.clk = 1; top.eval();
        printf("%d %u %u %u\n", k, top.r_o, top.x_o, top.w_o);
        top.clk = 0; top.eval();
        k++;
    }
    return 0;
}
