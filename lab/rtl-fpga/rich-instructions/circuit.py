"""The core v4 with richer instructions, made from the files of `../core-v4/rtl` by replacements of text, each found exactly once. Those files do not change.
It is for a measure of the longest path (`longest_path.py`) and is not the circuit of the engine: only the program port of the host is wider (72 bits).

    write(folder, field, split)      `field`: with the field step; `split`: the ALU in a stage of its own, one later. Both False: the core of today, word for word

The field step:  source `which` (1 a, 2 b, 3 c) becomes ((x >> lo) & (2^w - 1)) << pos; a MUX tests bit `bit` of c. Program word, 72 bits: 0-63 as today and
71:70 which, 69:66 lo, {65:64, 14:13} w - 1, 12:9 pos, 8:5 bit of the MUX. Bits 14:4 are source d, that a LUT with a field step does not have.
With `split` the ALU works at cycle t + 2 and its value enters the pipeline at stage 3: L has to be 4 or more, and no latency changes.
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(HERE, '..', 'core-v4', 'rtl')

WIDE = (                                                    # the program word
    ('input  logic [63:0] h_wd,\n  output logic [63:0] h_rd,', 'input  logic [71:0] h_wd,\n  output logic [63:0] h_rd,'),
    ('    logic [63:0] w;\n  } voce_t;', '    logic [71:0] w;\n  } voce_t;'),
    ('logic [63:0] im [0:P-1];', 'logic [71:0] im [0:P-1];'),
    ('  logic [63:0] im_q;\n', '  logic [71:0] im_q;\n'),
    ('  logic [63:0] testa;\n', '  logic [71:0] testa;\n'),
    ("testa <= prossima.w ^ {15'b0,", "testa <= prossima.w ^ {23'b0,"),
    ('wire [4:0] im_reg = registri(im_q);', "wire [4:0] im_reg = registri(im_q[63:0]) & {4'b1111, im_q[71:70] == 2'd0};"),
    ("2'd2: h_rd = im_q;", "2'd2: h_rd = im_q[63:0];"),
    ("  wire h_scrive = h_v && h_we && !attivo;", """  logic [1:0]  s1_which;
  logic [3:0]  s1_flo, s1_fw, s1_fpos, s1_bit;
  always_ff @(posedge clk) begin
    s1_which <= testa[71:70]; s1_flo <= testa[69:66]; s1_fw <= {testa[65:64], testa[14:13]}; s1_fpos <= testa[12:9];
    s1_bit <= (op_t == MUX) ? testa[8:5] : 4'd0;
  end
  wire h_scrive = h_v && h_we && !attivo;"""))
FIELD = '''  // the field step
  wire [15:0] fx = (s1_which == 2'd1) ? rd0[15:0] : (s1_which == 2'd2) ? rd1[15:0] : rd2[15:0];
  wire [15:0] fy = ((fx >> s1_flo) & (16'hFFFF >> (4'd15 - s1_fw))) << s1_fpos;
  wire [16:0] n0 = (s1_which == 2'd1) ? {1'b0, fy} : rd0;
  wire [16:0] n1 = (s1_which == 2'd2) ? {1'b0, fy} : rd1;
  wire [15:0] cb = rd2[15:0] >> s1_bit;
  wire [16:0] n2 = (s1_which == 2'd3) ? {1'b0, fy} : {rd2[16:1], (s1_op == MUX) ? cb[0] : rd2[0]};
  wire [16:0] n3 = rd3;
'''
NO_FIELD = '  wire [16:0] n0 = rd0, n1 = rd1, n2 = rd2, n3 = rd3;\n'
STAGE = '''  logic [4:0]  s2_op, s2_lo, s2_w, s2_f;
  logic [15:0] s2_imm;
  logic [3:0]  s2_k, s2_k2;
  logic [16:0] s2_0, s2_1, s2_2, s2_3;
  always_ff @(posedge clk) begin
    s2_op <= s1_op; s2_lo <= s1_lo; s2_w <= s1_w; s2_f <= s1_f; s2_imm <= s1_imm; s2_k <= s1_k; s2_k2 <= s1_k2;
    s2_0 <= n0; s2_1 <= n1; s2_2 <= n2; s2_3 <= n3;
  end
'''
PORTS = '''    .s1_op(s1_op), .s1_imm(s1_imm), .s1_k(s1_k), .s1_k2(s1_k2), .s1_lo(s1_lo), .s1_w(s1_w), .s1_f(s1_f),
    .rd0(rd0), .rd1(rd1), .rd2(rd2), .rd3(rd3), .ris(alu));'''
PORTS_SPLIT = PORTS.replace('(s1_', '(s2_')
VALUE = "    st_val[2] <= (s1_op == LST) ? {1'b0, rd1[15:0]} : alu;"
VALUE_2 = "  wire [16:0] val2 = (st_t[2] == 3'd2) ? {1'b0, mem_q} : (st_t[2] == 3'd6) ? {1'b0, cas_q} : st_val[2];"


def replaced(text, changes):
    for old, new in changes:
        if text.count(old) != 1:
            raise SystemExit(f'the core has changed: {text.count(old)} times {old[:80]!r}')
        text = text.replace(old, new)
    return text


def write(folder, field, split):
    with open(os.path.join(RTL, 'fnx4_core.sv'), encoding='utf-8') as f:
        core = f.read()
    if field:
        core = replaced(core, WIDE)
    if field or split:
        ports = (PORTS_SPLIT if split else PORTS).replace('.rd0(rd0), .rd1(rd1), .rd2(rd2), .rd3(rd3)', ', '.join(f'.rd{i}({"s2_" if split else "n"}{i})' for i in range(4)))
        head = '  logic [16:0] alu;\n'
        core = replaced(core, ((head, head + (FIELD if field else NO_FIELD) + (STAGE if split else '')), (PORTS, ports)))
    if split:                                               # a LST carries b in the pipeline, everything else takes the value of the ALU at stage 2
        core = replaced(core, ((VALUE, "    st_val[2] <= {1'b0, rd1[15:0]};\n    st_lst <= s1_op == LST;"), ('  always_ff @(posedge clk) begin\n    st_t[2] <= t1;', '  logic st_lst;\n  always_ff @(posedge clk) begin\n    st_t[2] <= t1;'),
                               (VALUE_2, VALUE_2.replace(': st_val[2];', ': st_lst ? st_val[2] : alu;')), ('if (L < 3) $fatal(1, "fnx4_core: L = %0d, serve L >= 3", L);', 'if (L < 4) $fatal(1, "the ALU has a stage of its own: L >= 4");')))
    for name, text in (('fnx4_core.sv', core), ('fnx4_alu.sv', open(os.path.join(RTL, 'fnx4_alu.sv'), encoding='utf-8').read())):
        with open(os.path.join(folder, name), 'w', encoding='utf-8') as f:
            f.write(text)
