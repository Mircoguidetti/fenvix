"""The mailbox read and written in the same cycle at the same place gives the old value: the same as the core of K1.   mailbox_net.py [--fault]
The attribute that sends the mailbox to the LUTs changes nothing in a simulation of the code, so the code alone proves little: here the core goes through Yosys
with its mailbox in LUTs, and the NETLIST that comes out, made of the memory cells of the FPGA, runs next to the code of K1 (frozen/k1), all outputs
compared at every cycle. Random deliveries and XRCV on 4 places, two copies each, and random writes and reads of the host while the core is
stopped. How many times the two met on the same place is counted: with none the test fails.
--fault: a mailbox that gives the new value; the test must fail. Only here, to have cells that can be simulated: program of 64 words and registers in
LUTs too, no local memory, no DSP, a queue of 256."""
import argparse
import glob
import os
import random
import re
import shutil
import subprocess
import sys
import tempfile

import core_alone as A

sys.path.insert(0, os.path.join(A.LAB, 'core-v4-shell'))
import stima_yosys as stima  # noqa: E402

ISA, TAB = A.prove4.ISA, A.prove4.TAB
CELLS = glob.glob(os.path.join(os.path.dirname(stima.YOSYS), '..', 'lib', 'python3*', 'site-packages', 'yowasp_yosys', 'share', 'xilinx', 'cells_sim.v'))[0]      # what each cell of the FPGA does
CYCLES, PERIOD, LEAST = 200000, 60, 5000
BENCH = r'''
module bench;
  logic clk = 0; always #1 clk = !clk;
  logic prep_inizio = 0, prep_fine = 0, attivo = 0, av = 0, fine = 0, j0 = 0, h_v = 0, h_we = 0, arr_v = 0, x_togli = 0, cw_v = 0;
  logic [8:0] rnd = 0; logic [1:0] h_sp = 0; logic [17:0] h_off = 0; logic [63:0] h_wd = 0; logic [7:0] arr_rd = 0; logic [15:0] arr_val = 0, cw_d = 0; logic [11:0] cw_a = 0;
  WIRES
  fnx4_core net (INPUTS, NEW);
  fnx4_core_before #(.P(64), .MEM(0), .XF(256)) old (INPUTS, OLD);
  logic [84:0] load [0:LOAD-1];
  initial $readmemh("load.hex", load);
  int t = 0, run = 0, met = 0, met_host = 0, reads = 0; logic compare = 0;
  always @(negedge clk) begin
    t <= t + 1;
    {prep_inizio, prep_fine, av, fine, h_v, h_we, cw_v, x_togli, arr_v} <= '0;
    if (t < LOAD) begin {h_we, h_sp, h_off, h_wd} <= load[t]; h_v <= 1; end
    else begin
      run <= run == 2600 ? 0 : run + 1;
      attivo <= run < 2000;
      if (run == 0) begin prep_inizio <= 1; j0 <= $urandom_range(1); end
      if (run == 20) prep_fine <= 1;
      if (run > 20 && run < 1990) begin
        av <= 1; fine <= (run - 20) % PERIOD == 0;
        cw_v <= $urandom_range(3) != 0; cw_a <= 12'($urandom_range(7)); cw_d <= 16'($urandom);
        x_togli <= old.x_w != old.x_r && !x_togli && $urandom_range(1) == 1;
      end
      if (run > 2020) begin                                          // stopped: the host writes, and at the same time the port reads the same place
        h_v <= 1; h_we <= $urandom_range(1) == 1; h_sp <= 3; h_off <= 18'(8192 + $urandom_range(7)); h_wd <= 64'($urandom);
      end
      if (run == 2600) compare <= 1;                                 // by then every place of the queue has been written: before, each core has its own random bits there
    end
  end
  always @(posedge clk) begin
    if (old.k_we && old.k_wa == old.k_ra) begin
      if (attivo && old.s1_v && old.s1_op == 5'd25) met <= met + 1;
      if (!attivo && h_v && t > LOAD) met_host <= met_host + 1;
    end
    if (attivo && old.s1_v && old.s1_op == 5'd25) reads <= reads + 1;
    if (compare && DIFFERENT) begin $display("WRONG at cycle %0d, %0d meetings before", t, met + met_host); $finish; end
    if (t == LOAD + CYCLES) begin $display("%0d cycles, %0d XRCV, %0d on the place being written in the same cycle; %0d more by the host: every output the same", CYCLES, reads, met, met_host); $finish; end
  end
endmodule
'''


def load():
    """what the host writes before: the program, its length, all the registers, the table and the mailbox"""
    r, x = random.Random(4), {}
    for t in range(PERIOD - 16):
        x[t] = ISA.codifica(TAB, 'XRCV', rd=10 + t % 16, posto=r.randrange(4)) if t % 4 else ISA.codifica(TAB, 'XSEND', slot=t, a=10 + r.randrange(16), u=0)
    words = [(2, t, w) for t, w in x.items()] + [(3, 32, len(x)), (3, 33, 0)] + [(3, i, r.getrandbits(16)) for i in range(32)]
    words += [(0, i, r.getrandbits(17)) for i in range(2048)] + [(3, 8192 + i, r.getrandbits(16)) for i in range(512)]
    return words


def run(fault):
    with open(A.make_rtl.file('fnx4_core.sv', A.RTL), encoding='utf-8') as f:
        new = f.read()
    if fault:
        new = A.make_rtl.change(new, [('cas_q <= cas[k_ra];', 'cas_q <= k_we && k_wa == k_ra ? (attivo ? cw_d : h_wd[15:0]) : cas[k_ra];')], 'the core')
    d = tempfile.mkdtemp(prefix='mailbox-')
    try:
        files = {'fnx4_core.sv': A.make_rtl.change(new, [('(* ram_style = "ultra" *) logic [WB-1:0] im [', '(* ram_style = "distributed" *) logic [WB-1:0] im [')], 'the core'),
                 'fnx4_alu.sv': open(A.make_rtl.file('fnx4_alu.sv', A.RTL), encoding='utf-8').read()}
        bank = open(A.make_rtl.file('rf_diviso_rete256_lutram.v', A.RTL), encoding='utf-8').read()
        old = open(A.OLD['pair-k1'], encoding='utf-8').read().replace('module fnx4_core #(', 'module fnx4_core_before #(')
        for n, text in {**files, 'bank.v': A.make_rtl.change(bank, [('  reg [D-1:0] m [0:(1<<A)-1];\n  always @(posedge clk) begin\n    if (we) m[wa] <= wd;\n    rd <= m[ra];\n  end\nendmodule\n\nmodule copia_lr_256',
                                                                      '  (* ram_style = "distributed" *) reg [D-1:0] m [0:(1<<A)-1];\n  always @(posedge clk) begin\n    if (we) m[wa] <= wd;\n    rd <= m[ra];\n  end\nendmodule\n\nmodule copia_lr_256')], 'the registers')}.items():
            with open(os.path.join(d, n), 'w', encoding='utf-8') as f:
                f.write(text)
        stima.yosys(d, 'read_slang --threads 1 --top fnx4_core -GP=64 -GMEM=0 -GXF=256 -GCAS_STYLE="distributed" fnx4_core.sv fnx4_alu.sv bank.v; write_rtlil a.il')
        stima.yosys(d, 'read_rtlil a.il; synth_xilinx -flatten -nodsp -noiopad -noclkbuf -family xcup -top fnx4_core; write_verilog -noattr net.v')
        with open(os.path.join(d, 'net.v'), encoding='utf-8') as f:
            net = f.read()
        mailbox = re.findall(r'^  (\w+) #\(.*?^  \) (\\cas\.\S+) ', net, re.M | re.S)
        mailbox = {kind for kind, _name in mailbox if kind.startswith('RAM')}
        assert mailbox and not any(k.startswith('RAMB') for k in mailbox), f'the mailbox is not in LUTs: {mailbox}'
        with open(os.path.join(d, 'load.hex'), 'w', encoding='utf-8') as f:
            words = load()
            f.write(''.join(f'{1 << 84 | sp << 82 | off << 64 | w:022x}\n' for sp, off, w in words))
        outputs = [x for x in A.OUTPUTS]
        ports = re.search(r'\) \(\n(.*?)\n\);', new, re.S)[1]
        width = {n: w for w, names in re.findall(r'^  output logic +(\[[^\]]*\])? *([\w, ]+?),? *(?://.*)?$', ports, re.M) for n in names.replace(' ', '').split(',')}
        text = BENCH
        for k, v in dict(WIRES='\n  '.join(f'wire {width[x]} n_{x}, o_{x};' for x in outputs), INPUTS=', '.join(f'.{x}({x})' for x in A.INPUTS), NEW=', '.join(f'.{x}(n_{x})' for x in outputs),
                         OLD=', '.join(f'.{x}(o_{x})' for x in outputs), DIFFERENT='{' + ', '.join('n_' + x for x in outputs) + '} != {' + ', '.join('o_' + x for x in outputs) + '}',
                         LOAD=str(len(words)), CYCLES=str(CYCLES), PERIOD=str(PERIOD)).items():
            text = re.sub(rf'\b{k}\b', lambda _m, v=v: v, text)
        for n, x in (('old.sv', old), ('bench.sv', text)):
            with open(os.path.join(d, n), 'w', encoding='utf-8') as f:
                f.write(x)
        A.rtl4._esegui(['verilator', '--binary', '-Wno-fatal', '-Wno-lint', '--x-initial', 'unique', '--x-assign', 'unique', '-j', '2', '--top-module', 'bench', '--Mdir', os.path.join(d, 'obj'),
                      *(os.path.join(d, n) for n in ('bench.sv', 'old.sv', 'net.v', 'fnx4_alu.sv', 'bank.v')), CELLS])
        r = subprocess.run([os.path.join(d, 'obj', 'Vbench'), '+verilator+rand+reset+2', '+verilator+seed+7'], cwd=d, capture_output=True, text=True)
        said = next((x for x in r.stdout.splitlines() if 'cycles,' in x or 'WRONG' in x), r.stdout[-500:] + r.stderr[-500:])
        met = re.search(r'(\d+) on the place .*?; (\d+) more', said)
        return bool(met) and int(met[1]) >= LEAST and int(met[2]) >= LEAST, f'mailbox in {" ".join(sorted(mailbox))}: {said}'
    finally:
        shutil.rmtree(d, ignore_errors=True)


if __name__ == '__main__':
    a = argparse.ArgumentParser()
    a.add_argument('--fault', action='store_true')
    good, text = run(a.parse_args().fault)
    print(text)
    sys.exit(not good)
