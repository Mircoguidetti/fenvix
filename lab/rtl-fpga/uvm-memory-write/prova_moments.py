"""Closing proof 3: one word of a memory written at each nanosecond of a clock cycle, and in the instant of the edge before, during and after it, while the chip
does nothing with that word (0), writes it (1), reads it into a register (2) or shows it on an output (3). The wrapper must do what the chip in
Verilator does, or refuse with a message and write nothing, or stop with a message. Never another value without a message.
Usage: venv/bin/python -I prova_moments.py WORK"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
G1 = os.path.realpath(os.path.join(HERE, '..', 'g1-g2'))
REGS = os.path.join(HERE, '..', 'uvm-registers')
TOOLS = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
UVM = f'{TOOLS}/src-verilator/test_regress/t/uvm/v2020_3_2/dpi'
CHIP = os.path.join(HERE, 'chips', 'busy.v')
BENCH = """`timescale 1ns/100ps
module tb;
  import uvm_pkg::*;
  bit clk = 0; reg [7:0] d = 1; wire [7:0] q, now;
  busy dut(.clk(clk), .d(d), .q(q), .now(now));
  int word, when, where, got = -1; uvm_hdl_data_t v; string s;
  task put(); v = 8'hA5; got = uvm_hdl_deposit($sformatf("tb.dut.m[%0d]", word), v); $display("RESULT %0d", got); endtask
  task show(); for (int i = 0; i < 4; i++) begin v = 0; void'(uvm_hdl_read($sformatf("tb.dut.m[%0d]", i), v)); $write(" %h", v[7:0]); end $display(" q %h now %h", q, now); endtask
  // rising edges at 5, 15, ...; the write between 100 and 110. where 1: in the process that makes the edge, before it; 2: after `#0`; 3: at the update
  always #5 begin if (where == 1 && $time == 105) put(); clk = !clk; if (where == 2 && $time == 105) begin #0 put(); end end
  always @(negedge clk) d = d + 3;
  initial begin
    void'($value$plusargs("WORD=%d", word)); void'($value$plusargs("WHEN=%d", when)); void'($value$plusargs("WHERE=%d", where));
    if (where == 0) begin #(100 + when) if (when == 5) begin #0; end put(); end
    else if (where == 3) begin @(posedge clk); wait ($time == 105); fork begin d <= d; #0; #0; #0 put(); end join end
  end
  initial begin
    // never in an instant of a write or of an edge
    #103.5; for (int i = 0; i < 6; i++) begin $write("%0d", i); show(); #(i ? 5 : 3); end
    $display("END"); $finish;
  end
endmodule
"""


def main():
    work = os.path.abspath(sys.argv[1])
    os.makedirs(work, exist_ok=True)
    r = subprocess.run([sys.executable, '-I', f'{G1}/genera.py', '--top', 'busy', '--verilog', CHIP, '--backdoor', '--accetta-rapporto', '-o', f'{work}/gen'], capture_output=True, text=True)
    if r.returncode:
        sys.exit(r.stdout[-300:] + r.stderr[-300:])
    tb = os.path.join(work, 'tb.sv')
    with open(tb, 'w') as fh:
        fh.write(BENCH)
    common = ['verilator', '--binary', '--timing', '-Wno-fatal', '-Wno-lint', '-Wno-style', '-j', '2', '--top-module', 'tb', '--x-assign', '0', '--x-initial', '0', '-CFLAGS', '-O1',
              os.path.join(REGS, 'mini_uvm.sv')]
    builds = {'chip': [*common, '--vpi', '--public-flat-rw', CHIP, tb, os.path.join(REGS, 'uvm_hdl_chip.cpp'), '-CFLAGS', f'-I{UVM}'],
              'wrapper': [*common, f'{G1}/fnx_uvm.sv', f'{work}/gen/guscio_busy.sv', tb, f'{work}/gen/guscio_busy.cpp',
                          *(f'{G1}/{x}' for x in ('guscio_comune.cpp', 'nomi.cpp', 'uvm_hdl_fnx.cpp')), f'{G1}/../fase2/modello/motore.cpp', '-CFLAGS', f'-I{G1}', '-CFLAGS', '-std=c++17']}
    going = {k: subprocess.Popen([*x, '-Mdir', f'{work}/{k}'], stdout=open(f'{work}/{k}.log', 'w'), stderr=subprocess.STDOUT) for k, x in builds.items()}
    if any([p.wait() for p in going.values()]):
        sys.exit(f'a bench does not build, see {work}/*.log')
    wrong, count = 0, {}
    for word in range(4):
        for where, when in [*((0, t) for t in range(10)), (1, 5), (2, 5), (3, 5)]:
            out = {}
            for k in (*builds, 'nothing'):          # nothing: the wrapper without the write
                p = subprocess.run([f'{work}/{k if k in builds else "wrapper"}/Vtb', f'+WORD={word}', f'+WHEN={when}', f'+WHERE={where if k in builds else 9}'], capture_output=True, text=True)
                text = p.stdout + p.stderr
                out[k] = p.returncode, re.findall(r'^\d+(?: [0-9a-f]+){4} q .*', text, re.M), re.findall(r'RESULT (\d)', text), re.findall(r'(?:FNX/HDL|guscio busy: (?!\d+ Vcycle)).*', text)
            (_c, chip, ran, _m), (code, got, result, message) = out['chip'], out['wrapper']
            if ran != ['1'] or len(chip) != 6:
                kind = 'WRONG: the chip was not written'
            elif code:
                kind = 'stop with a message' if message and got == chip[:len(got)] else 'WRONG: a stop without a message'
            elif result == ['0']:
                kind = 'refused with a message' if message and got == out['nothing'][1] else 'WRONG: refused, and written or without a message'
            else:
                kind = 'as the chip' if got == chip and not message else f'WRONG: chip {chip} wrapper {got}'
            wrong += kind.startswith('WRONG')
            count[kind.split(':')[0]] = count.get(kind.split(':')[0], 0) + 1
            if where or when == 5 or kind.startswith('WRONG'):
                print(f'word {word}, {"at " + str(when) + " ns" if not where else ("", "before the edge", "after the edge, #0", "after the edge, #0 three times")[where]}: {kind}{": " + message[0][:150] if message else ""}')
    print(', '.join(f'{k} {n}' for k, n in sorted(count.items())))
    want = {'as the chip': 36, 'refused with a message': 12, 'stop with a message': 4}
    if count != want:
        print(f'WRONG: expected {want}')
    sys.exit(count != want)


if __name__ == '__main__':
    main()
