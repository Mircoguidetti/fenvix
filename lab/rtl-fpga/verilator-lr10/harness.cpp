// Runs the chip from reset to $finish and times only the simulation loop.
// Same steps as Parendi's workloads/common/VHarness.cpp (clk toggled, one eval per edge, cycles = time / 2 - 1), plus:
//   - the exact number of threads goes to Verilator (FNX_THREADS), so that it can place them on the cores by itself;
//     when numactl already restricts the CPUs, Verilator leaves the placement alone (verilated_threads.cpp, numaAssign);
//   - model construction and memory loading are outside the timed part, except the first eval;
//   - the speed of every 50,000 cycles is printed, to see whether it depends on what the program is doing.
#include <verilated.h>

#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <memory>

#include "VMain.h"

double sc_time_stamp() { return 0; }

int main(int argc, char** argv) {
    using Clock = std::chrono::steady_clock;
    const auto since = [](Clock::time_point from) { return std::chrono::duration<double>(Clock::now() - from).count(); };
    const long window = 50000;

    const auto context = std::make_unique<VerilatedContext>();
    if (const char* n = std::getenv("FNX_THREADS")) context->threads(std::atoi(n));
    context->commandArgs(argc, argv);
    const auto top = std::make_unique<VMain>(context.get());

    long edges = 0;
    top->clk = 0;
    const auto start = Clock::now();
    auto last = start;
    while (!context->gotFinish()) {
        ++edges;
        top->clk = !top->clk;
        top->eval();
        if (edges % (2 * window) == 0) {
            std::printf("WINDOW %ld %.4f\n", edges / 2, window / since(last) / 1e3);
            last = Clock::now();
        }
    }
    const double seconds = since(start);
    const long cycles = edges / 2;
    std::printf("TIMED cycles %ld seconds %.4f khz %.4f\n", cycles - 1, seconds, cycles / seconds / 1e3);
    top->final();  // prints the fingerprints of the memory (SimRAMLoadHex.sv)
    return 0;
}
