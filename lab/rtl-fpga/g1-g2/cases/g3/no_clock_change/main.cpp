// a C++ bench (cocotb does the same): it changes the inputs and calls eval() with no edge, and never advances the time
#include "Vk.h"
#include "verilated.h"
#include <cstdio>
int main(int c, char **v) {
    VerilatedContext ctx; ctx.commandArgs(c, v); Vk t{&ctx};
    t.clk = 0; t.a = 3; t.b = 4; t.eval(); printf("%d %d %d\n", t.sum, t.more, t.q);
    for (int i = 0; i < 40; i++) {
        t.a = i * 7; t.eval(); printf("a %d %d %d\n", t.sum, t.more, t.q);
        t.b = i * 3 + 1; t.eval(); printf("b %d %d %d\n", t.sum, t.more, t.q);
        t.b = i ^ 5; t.clk = 1; t.eval(); printf("up %d %d %d\n", t.sum, t.more, t.q);
        t.a = i; t.clk = 0; t.eval(); printf("down %d %d %d\n", t.sum, t.more, t.q);
    }
    t.final();
}
