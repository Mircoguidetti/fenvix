// Banco Verilator: a ogni ciclo imposta d (dal file), fronte di salita di clk, stampa lo stato, poi clk=0.
#include "Vdiv.h"
#include "verilated.h"
#include <cstdio>
int main(int argc, char** argv) {
    VerilatedContext ctx; ctx.commandArgs(argc, argv);
    Vdiv top{&ctx};
    unsigned d; int k = 0;
    top.clk = 0; top.d = 0; top.eval();
    while (scanf("%u", &d) == 1) {
        top.d = d; top.eval();          // ingressi del ciclo k, clock basso
        top.clk = 1; top.eval();        // fronte
        printf("%d %u %u %u %u\n", k, top.div_o, top.a_o, top.b_o, top.c_o);
        top.clk = 0; top.eval();
        k++;
    }
    return 0;
}
