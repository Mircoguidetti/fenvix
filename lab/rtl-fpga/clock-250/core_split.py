#!/usr/bin/env python3
"""A PROPOSAL for the core with 5 stages, tried only in copies: core-v4/rtl/fnx4_core.sv belongs to the work of the lane and is not touched here.
   core_split.py TREE       TREE: a copy made by stages_copy.py (5 stages). Changes its core
Today, from the instruction at the head (cycle t): t+1 registers read and calculation, or address and memory; t+2 choice between memory, mailbox and calculation; t+3 and t+4 only wait, the
write is at the end of t+4. The two slowest paths of the real synthesis are inside t+1 (229.9 and 230.0 MHz) and t+2 (235.4). With the same 5 stages (or more):
   t+1  registers read, and nothing else        t+2  calculation; address and memory        t+3  the word of the memory goes into a register, alone        t+4  choice and write
The memory is read one cycle later than today: the ISA (2.4) already forbids to read a word while a write to it is under way. The mailbox is read when it is today."""
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import stages_copy  # noqa: E402

S1 = ('v', ''), ('op', '[4:0]'), ('lo', '[4:0]'), ('w', '[4:0]'), ('f', '[4:0]'), ('imm', '[15:0]'), ('k', '[3:0]'), ('k2', '[3:0]'), ('base', '[14:0]'), ('rd', '[10:0]'), ('core', '[10:0]'), ('to_lane', '')
SECOND = '''  // ---------------------------------------------------------------- stage 2 (cycle t+2): the instruction and the four values just read, in registers
''' + ''.join(f'  logic {w:7}s2_{n};\n' for n, w in S1) + '''  logic [16:0] q0, q1, q2, q3;
  always_ff @(posedge clk) begin
''' + ''.join(f'    s2_{n} <= s1_{n};\n' for n, _ in S1) + '''    q0 <= rd0; q1 <= rd1; q2 <= rd2; q3 <= rd3;
  end
  wire         s2_lane = LANE != 0 && s2_to_lane;                       // the message is for the lane
'''
LANE = '  wire         s1_lane = LANE != 0 && s1_to_lane;                       // the message is for the lane\n'
HOST = '  wire h_scrive = h_v && h_we && !attivo;'
FIRST, PIPE, WRITES = '  logic [2:0]  t1;\n', '  always_ff @(posedge clk) begin\n    st_t[2] <= t1;', '  // ---------------------------------------------------------------- scritture\n'
LAST = '''  logic [15:0] cas_q2, mem_r;
  always_ff @(posedge clk) begin
    st_t[3] <= t1;      st_chi[3] <= chi1;      st_rd[3] <= s2_rd[7:0]; st_val[3] <= (s2_op == LST) ? {1'b0, q1[15:0]} : alu; cas_q2 <= cas_q;                  // end of t+2
    st_t[4] <= st_t[3]; st_chi[4] <= st_chi[3]; st_rd[4] <= st_rd[3];   st_val[4] <= (st_t[3] == 3'd6) ? {1'b0, cas_q2} : st_val[3]; mem_r <= mem_q;           // end of t+3
  end
  wire [2:0]  kind4 = (st_t[4] == 3'd2 || st_t[4] == 3'd6) ? 3'd1 : st_t[4];
  wire [16:0] val4 = (st_t[4] == 3'd2) ? {1'b0, mem_r} : st_val[4];
  if (L < 5) begin : g_split  core_split_needs_5_stages u_split ();  end
  for (genvar i = 5; i <= L - 1; i++) begin : g_wait                 // with more than 5 stages, the others only wait
    always_ff @(posedge clk) begin
      st_t[i] <= (i == 5) ? kind4 : st_t[i-1]; st_chi[i] <= st_chi[i-1]; st_rd[i] <= st_rd[i-1]; st_val[i] <= (i == 5) ? val4 : st_val[i-1];
    end
  end
  localparam int U = L - 1;                // last stage, cycle t+L-1
  wire [2:0]  tu = (U == 4) ? kind4 : st_t[U];
  wire [16:0] vu = (U == 4) ? val4 : st_val[U];

'''


def split(text):
    text = stages_copy.change(text, [
        (LANE, ''), (HOST, SECOND + HOST),
        ('.s1_op(s1_op), .s1_imm(s1_imm), .s1_k(s1_k), .s1_k2(s1_k2), .s1_lo(s1_lo), .s1_w(s1_w), .s1_f(s1_f),\n    .rd0(rd0), .rd1(rd1), .rd2(rd2), .rd3(rd3), .ris(alu)',
         '.s1_op(s2_op), .s1_imm(s2_imm), .s1_k(s2_k), .s1_k2(s2_k2), .s1_lo(s2_lo), .s1_w(s2_w), .s1_f(s2_f),\n    .rd0(q0), .rd1(q1), .rd2(q2), .rd3(q3), .ris(alu)'),
        ("{1'b0, s1_base} + rd0[15:0]", "{1'b0, s2_base} + q0[15:0]")], 'fnx4_core.sv')
    a, b, c = (text.index(x) for x in (FIRST, PIPE, WRITES))
    kind = stages_copy.change(text[a:b], [('s1_rd', 's2_rd', 2), ('s1_lane', 's2_lane', 2), ('s1_v', 's2_v'), ('s1_op', 's2_op'), ('s1_core', 's2_core'), ('rd2[0]', 'q2[0]')], 'the kind of instruction')
    return text[:a] + kind + LAST + text[c:]


if __name__ == '__main__':
    if len(sys.argv) != 2 or not os.path.exists(os.path.join(sys.argv[1], stages_copy.MARK)):
        sys.exit(__doc__)
    path = os.path.join(sys.argv[1], 'lab', 'rtl-fpga', 'core-v4', 'rtl', 'fnx4_core.sv')
    with open(path, encoding='utf-8') as f:
        new = split(f.read())
    with open(path, 'w', encoding='utf-8') as f:
        f.write(new)
    # a read of the memory that meets a write to another quarter of its row: today L - 2 cycles after the LST, here L - 3. The programs that look for it (`random`, `whole`) follow
    path = os.path.join(sys.argv[1], 'lab', 'rtl-fpga', 'cl-v4-exchange', 'bench', 'core_alone.py')
    with open(path, encoding='utf-8') as f:
        new = stages_copy.change(f.read(), [('        while t in x or t + L - 2 in x:', '        while t in x or t + L - 3 in x:'), ("        x[t + L - 2] = ('LLD'", "        x[t + L - 3] = ('LLD'")], 'core_alone.py')
    with open(path, 'w', encoding='utf-8') as f:
        f.write(new)
    subprocess.run([sys.executable, os.path.join(sys.argv[1], 'lab', 'rtl-fpga', 'cl-v4-exchange', 'make_rtl.py')], check=True, stdout=subprocess.DEVNULL)       # the list that the exchange checks
    print(f'the core of {sys.argv[1]} is split')
