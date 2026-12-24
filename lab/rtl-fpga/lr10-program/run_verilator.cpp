// Runs the same FnxTop that is converted, in Verilator, with the same stimulus, and writes the same trace as run_model.cpp.
// ports.inc is written by build_verilator.sh from the list of outputs in harness.py.
// Usage: run_verilator WORDS.hex CYCLES TRACE [K]      stops K cycles (default 4) after test_done, or after CYCLES (exit code 3)
#include <chrono>
#include <memory>

#include "VFnxTop.h"
#include "stimulus.h"
#include "verilated.h"

int main(int argc, char **argv) {
    if (argc < 4) return 2;
    Stimulus stimulus(argv[1]);
    const long limit = atol(argv[2]), after = argc > 4 ? atol(argv[4]) : 4;
    FILE *trace = fopen(argv[3], "w");
    if (!trace || limit < 1) return 2;
    auto top = std::make_unique<VFnxTop>();
    long done_at = -1, cycle = 0;
#define NAME(name, digits) fputs(" " #name, trace);
#define VALUE(name, digits) fprintf(trace, " %0*llx", digits, (unsigned long long)top->name);
    fputs("cycle reset", trace);
#include "ports_names.inc"
    fputc('\n', trace);
    auto begin = std::chrono::steady_clock::now();
    for (; cycle < limit && (done_at < 0 || cycle <= done_at + after); cycle++) {
        top->reset = stimulus.reset(cycle); top->load_en = stimulus.load(cycle);
        top->load_addr = stimulus.address(cycle); top->load_data = stimulus.data(cycle);
        top->clock = 0; top->eval();
        fprintf(trace, "%ld %d", cycle, (int)top->reset);
#include "ports_values.inc"
        fputc('\n', trace);
        if (top->test_done && done_at < 0) done_at = cycle;
        top->clock = 1; top->eval();
    }
    double s = std::chrono::duration<double>(std::chrono::steady_clock::now() - begin).count();
    printf("Verilator, FnxTop: %ld cycles in %.1f s; test_done at cycle %ld (%ld after the reset fell), value %llu\n", cycle, s, done_at,
           done_at - stimulus.reset_cycles, (unsigned long long)top->test_value);
    top->final();
    return fclose(trace) ? 2 : done_at >= 0 ? 0 : 3;
}
