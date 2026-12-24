"""Writes FnxTop as a replay of recorded outputs (tb/replay.cpp): same ports as the chip, no logic. Usage: python3 -I gen_replay.py CORES > replay_top.sv
The outputs stay visible to the simulator (public), so that a run without a bench pays for them like the others."""
import sys

n = int(sys.argv[1])
W = 435
bus = [('a_valid', 1), ('a_bits_opcode', 3), ('a_bits_param', 3), ('a_bits_size', 3), ('a_bits_source', 4), ('a_bits_address', 32), ('a_bits_mask', 8),
       ('a_bits_data', 64), ('a_bits_corrupt', 1), ('d_ready', 1)]
ins = [('a_ready', 1), ('d_valid', 1), ('d_bits_opcode', 3), ('d_bits_param', 2), ('d_bits_size', 3), ('d_bits_source', 4), ('d_bits_sink', 1),
       ('d_bits_denied', 1), ('d_bits_data', 64), ('d_bits_corrupt', 1)]
ports, assigns, lo = [], [], 0
for b in ('mem', 'mmio'):
    for f, w in bus:
        pw = 31 if b == 'mmio' and f == 'a_bits_address' else w
        ports.append(f'  output [{pw - 1}:0] {b}_tl_0_{f}')
        assigns.append(f'  assign {b}_tl_0_{f} = o[{lo} +: {pw}];')
        lo += w
    ports += [f'  input [{w - 1}:0] {b}_tl_0_{f}' for f, w in ins]
assert lo == 240
for k in range(n):
    ports.append(f'  output [{W - 1}:0] tile{k}_tl')
    assigns.append(f'  assign tile{k}_tl = o[{lo + W * k} +: {W}];')
i = ("160'({mem_tl_0_d_bits_data, mmio_tl_0_d_bits_source, mmio_tl_0_d_bits_size, mmio_tl_0_d_bits_opcode, mmio_tl_0_d_valid, mmio_tl_0_a_ready,\n"
     "    mem_tl_0_d_bits_source, mem_tl_0_d_bits_size, mem_tl_0_d_bits_opcode, mem_tl_0_d_valid, mem_tl_0_a_ready, reset})")
print(f'''// Written by gen_replay.py
module FnxTop (
  input clock, input reset,
''' + ',\n'.join(ports) + f'''
);
  localparam int OUT = {240 + W * n}, IN = 160;
  import "DPI-C" function int  rp_open(string file, string patch, string inlog, int out_bits, int in_bits);
  import "DPI-C" function void rp_next(input bit start, input bit [IN-1:0] i, output bit [OUT-1:0] o);
  import "DPI-C" function void rp_close(input bit checked);
  bit [OUT-1:0] o /*verilator public_flat_rd*/;
  bit checked = 1;
  initial begin
    string file, patch, inlog;
    if (!$value$plusargs("REPLAY=%s", file)) begin $display("missing +REPLAY"); $finish; end
    void'($value$plusargs("PATCH=%s", patch)); void'($value$plusargs("INLOG=%s", inlog));
    if ($test$plusargs("NO_INPUTS")) checked = 0;
    void'(rp_open(file, patch, inlog, OUT, IN));
    rp_next(1, '0, o);
  end
  always @(posedge clock) begin
    bit [OUT-1:0] n;
    rp_next(0, {i}, n);
    o <= n;
  end
  final rp_close(checked);
''' + '\n'.join(assigns) + '\nendmodule')
