"""The core v4 and the lane with richer instructions, made from `../core-v4/rtl` and `../corsia-calendario/registri/corsia.v` by replacements of text, each found
exactly once. Those files do not change. This is for a measure of the longest path (`longest_path.py`), with a proof that it computes the right values
(`circuit_test.py`). It is not the circuit of the engine: there the program port of the host is 64 bits wide.

    write(folder, field, alu)        the core: `field`: with the field step; `alu`: the cycle after the issue in which the ALU works, 1 today, 2 or 3
    write_lane(folder, field, late)  the lane of Lf 4: `late`: the ALU one cycle later, where there is a register that does nothing

No form changes the latency. With `alu` = a the value of the ALU enters the pipeline at stage a + 1, so L has to be a + 2 or more: today 3, and 5 for a = 3.

The field step: source `which` (1 a, 2 b, 3 c) becomes ((x >> lo) & (2^w - 1)) << pos, with lo + w <= 16 and pos + w <= 16. That is x turned right by lo - pos places,
and a mask: the program holds rot = (lo - pos) mod 16, w and pos, and the mask is ready before the value is. A MUX tests bit `bit` of c.
Core, word of 72 bits: 0-63 as today and 71:70 which, 69:66 rot, {65:64, 14:13} w - 1, 12:9 pos, 8:5 bit. Bits 14:4 are source d, that a LUT with a field step
does not have. FLD is a SHR of 0 places with a field step.
Lane: `fw`, 18 bits for each slot: 17:16 which, 15:12 rot, 11:8 w - 1, 7:4 pos, 3:0 bit.
"""
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(HERE, '..', 'core-v4', 'rtl')
LANE = os.path.join(HERE, '..', 'corsia-calendario', 'registri', 'corsia.v')


def replaced(text, changes):
    for old, new in changes:
        if text.count(old) != 1:
            raise SystemExit(f'the circuit has changed: {text.count(old)} times {old[:80]!r}')
        text = text.replace(old, new)
    return text


def read(name):
    with open(name, encoding='utf-8') as f:
        return f.read()


# ------------------------------------------------------------------------------------------------------------------------------------------- core
WIDE = (                                                    # the program word, and what the field step needs one cycle after the issue
    ('input  logic [63:0] h_wd,\n  output logic [63:0] h_rd,', 'input  logic [71:0] h_wd,\n  output logic [63:0] h_rd,'),
    ('    logic [63:0] w;\n  } voce_t;', '    logic [71:0] w;\n  } voce_t;'),
    ('logic [63:0] im [0:P-1];', 'logic [71:0] im [0:P-1];'),
    ('  logic [63:0] im_q;\n', '  logic [71:0] im_q;\n'),
    ('  logic [63:0] testa;\n', '  logic [71:0] testa;\n'),
    ("testa <= prossima.w ^ {15'b0,", "testa <= prossima.w ^ {23'b0,"),
    ('wire [4:0] im_reg = registri(im_q);', "wire [4:0] im_reg = registri(im_q[63:0]) & {4'b1111, im_q[71:70] == 2'd0};"),
    ("2'd2: h_rd = im_q;", "2'd2: h_rd = im_q[63:0];"),
    ("  wire h_scrive = h_v && h_we && !attivo;", """  logic [1:0]  s1_which;
  logic [3:0]  s1_rot, s1_bit;
  logic [15:0] s1_mask;
  always_ff @(posedge clk) begin
    s1_which <= testa[71:70]; s1_rot <= testa[69:66];
    s1_mask <= (16'hFFFF >> (4'd15 - {testa[65:64], testa[14:13]})) << testa[12:9];
    s1_bit <= (op_t == MUX && testa[63:60] != 4'hF) ? testa[8:5] : 4'd0;
  end
  wire h_scrive = h_v && h_we && !attivo;"""))
TURN = '''  // the field step: the source turned, then masked and put in its place
  wire [15:0] fx = (s1_which == 2'd1) ? rd0[15:0] : (s1_which == 2'd2) ? rd1[15:0] : rd2[15:0];
  wire [15:0] ft = 16'({fx, fx} >> s1_rot);
  wire [15:0] cb = 16'(rd2[15:0] >> s1_bit);
'''
PUT = '''  wire [16:0] n0 = (@which == 2'd1) ? {1'b0, @t & @mask} : @0;
  wire [16:0] n1 = (@which == 2'd2) ? {1'b0, @t & @mask} : @1;
  wire [16:0] n2 = (@which == 2'd3) ? {1'b0, @t & @mask} : {@2[16:1], (@op == MUX) ? @c : @2[0]};
  wire [16:0] n3 = @3;
'''
FIELDS = (('op', 5), ('lo', 5), ('w', 5), ('f', 5), ('imm', 16), ('k', 4), ('k2', 4))
HALF = ('which', 2), ('mask', 16)
PORTS = '''    .s1_op(s1_op), .s1_imm(s1_imm), .s1_k(s1_k), .s1_k2(s1_k2), .s1_lo(s1_lo), .s1_w(s1_w), .s1_f(s1_f),
    .rd0(rd0), .rd1(rd1), .rd2(rd2), .rd3(rd3), .ris(alu));'''


def registers(to, start, values, half):
    """a stage: what the ALU needs of the instruction from `start` to `to`, and the sources from `values`"""
    names = FIELDS + (HALF if half else ())
    out = ''.join(f'  logic [{n - 1}:0] {to}_{x};\n' for x, n in names) + ''.join(f'  logic [16:0] {to}_{i};\n' for i in range(4))
    out += f'  logic [15:0] {to}_t;\n  logic {to}_c;\n' if half else ''
    out += '  always_ff @(posedge clk) begin\n    ' + ' '.join(f'{to}_{x} <= {start}_{x};' for x, _n in names) + '\n    '
    out += ' '.join(f'{to}_{i} <= {v};' for i, v in enumerate(values)) + (f' {to}_t <= ft; {to}_c <= cb[0];' if half else '')
    return out + '\n  end\n'


def put(at, sources, turned, bit):
    text = PUT.replace('@which', f'{at}_which').replace('@mask', f'{at}_mask').replace('@op', f'{at}_op').replace('@t', turned).replace('@c', bit)
    return re.sub(r'@(\d)', lambda m: sources[int(m.group(1))], text)


def write(folder, field, alu):
    core = read(os.path.join(RTL, 'fnx4_core.sv'))
    if field:
        core = replaced(core, WIDE)
    if field or alu > 1:
        plain, new = [f'rd{i}' for i in range(4)], [f'n{i}' for i in range(4)]
        if field and alu == 3:                              # turned in the first cycle, masked in the second
            logic = TURN + registers('q', 's1', plain, True) + put('q', [f'q_{i}' for i in range(4)], 'q_t', 'q_c') + registers('u', 'q', new, False)
        elif field:
            logic = TURN + put('s1', plain, 'ft', 'cb[0]') + (registers('u', 's1', new, False) if alu == 2 else '')
        else:
            logic = registers('q', 's1', plain, False) if alu == 3 else ''
            logic += registers('u', 'q' if alu == 3 else 's1', [f'q_{i}' for i in range(4)] if alu == 3 else plain, False)
        at, values = ('u', [f'u_{i}' for i in range(4)]) if alu > 1 else ('s1', new)
        ports = '    ' + ', '.join(f'.s1_{x}({at}_{x})' for x, _n in FIELDS) + ',\n    ' + ', '.join(f'.rd{i}({v})' for i, v in enumerate(values)) + ', .ris(alu));'
        head = '  logic [16:0] alu;\n'
        core = replaced(core, ((head, head + logic), (PORTS, ports)))
    if alu > 1:                                             # a LST carries b in the pipeline from the start, everything else takes the value of the ALU later
        core = replaced(core, (("    st_val[2] <= (s1_op == LST) ? {1'b0, rd1[15:0]} : alu;", "    st_val[2] <= {1'b0, rd1[15:0]};\n    st_alu[2] <= !(s1_op == LST || s1_op == LLD || s1_op == XRCV);\n"
                                f"    for (int i = 3; i <= {alu}; i++) st_alu[i] <= st_alu[i-1];"),
                               ('  always_ff @(posedge clk) begin\n    st_t[2] <= t1;', f'  logic st_alu [2:{alu}];           // does the value come from the ALU?\n  always_ff @(posedge clk) begin\n    st_t[2] <= t1;'),
                               ('        st_val[i] <= (i == 3) ? val2 : st_val[i-1];', f'        st_val[i] <= (i == {alu + 1} && st_alu[{alu}]) ? alu : (i == 3) ? val2 : st_val[i-1];'),
                               ('if (L < 3) $fatal(1, "fnx4_core: L = %0d, serve L >= 3", L);', f'if (L < {alu + 2}) $fatal(1, "the ALU works {alu} cycles after the issue: L >= {alu + 2}");')))
    for name, text in (('fnx4_core.sv', core), ('fnx4_alu.sv', read(os.path.join(RTL, 'fnx4_alu.sv')))):
        with open(os.path.join(folder, name), 'w', encoding='utf-8') as f:
            f.write(text)


# ------------------------------------------------------------------------------------------------------------------------------------------- lane
LATE = '''  // ---------------- one more register before the ALU, and one less after it: `K`
  reg [16:0] opnd_s [0:NP-1];
  reg [4:0] op1_s [0:S-1]; reg [11:0] rd1_s [0:S-1]; reg [11:0] a1_s [0:S-1]; reg [11:0] b1_s [0:S-1]; reg [11:0] c1_s [0:S-1]; reg [4:0] f1_s [0:S-1]; reg v1_s [0:S-1];
  integer y;
  always @(posedge clk) begin
    for (y = 0; y < NP; y = y + 1) opnd_s[y] <= @x[y];
    for (y = 0; y < S; y = y + 1) begin
      op1_s[y] <= op1[y]; rd1_s[y] <= rd1[y]; a1_s[y] <= a1[y]; b1_s[y] <= b1[y]; c1_s[y] <= c1[y]; f1_s[y] <= f1[y]; v1_s[y] <= v1[y];
    end
  end
'''
LANE_FIELD = '''  // ---------------- the field step
  reg [1:0] w0 [0:S-1]; reg [1:0] w1 [0:S-1]; reg [3:0] r0 [0:S-1]; reg [3:0] r1 [0:S-1]; reg [3:0] t0 [0:S-1]; reg [3:0] t1 [0:S-1];
  reg [3:0] n0 [0:S-1]; reg [3:0] z0 [0:S-1]; reg [15:0] m1 [0:S-1];
  integer h;
  always @(posedge clk)
    for (h = 0; h < S; h = h + 1) begin
      {w0[h], r0[h], n0[h], z0[h], t0[h]} <= fw[h*18 +: 18];
      w1[h] <= w0[h]; r1[h] <= r0[h]; m1[h] <= (16'hFFFF >> (4'd15 - n0[h])) << z0[h]; t1[h] <= (op0[h] == 5'd20) ? t0[h] : 4'd0;
    end
  reg [16:0] opnd_f [0:NP-1];
  always @* begin : field
    integer g2, e2; reg [15:0] fx, ft, cb; reg [31:0] fd2;
    for (g2 = 0; g2 < S; g2 = g2 + 1) begin
      for (e2 = 0; e2 < 4; e2 = e2 + 1) opnd_f[g2*4+e2] = opnd[g2*4+e2];
      fx = (w1[g2] == 2'd1) ? opnd[g2*4][15:0] : (w1[g2] == 2'd2) ? opnd[g2*4+1][15:0] : opnd[g2*4+2][15:0];
      fd2 = {fx, fx} >> r1[g2]; ft = fd2[15:0] & m1[g2];
      cb = opnd[g2*4+2][15:0] >> t1[g2];
      if (op1[g2] == 5'd20) opnd_f[g2*4+2][0] = cb[0];
      if (w1[g2] == 2'd1) opnd_f[g2*4] = {1'b0, ft};
      if (w1[g2] == 2'd2) opnd_f[g2*4+1] = {1'b0, ft};
      if (w1[g2] == 2'd3) opnd_f[g2*4+2] = {1'b0, ft};
    end
  end
'''


def write_lane(folder, field, late):
    text = read(LANE)
    head, mark, tail = text.partition('  reg [16:0] res [0:S-1];\n')
    if not mark:
        raise SystemExit('the lane has changed')
    if late:
        tail = re.sub(r'\b(opnd|op1|rd1|a1|b1|c1|f1|v1)\b', r'\1_s', tail)
        head = replaced(head, (('localparam K = LF - 1 - PRE; ', 'localparam K = LF - 2 - PRE; '),))
    elif field:
        tail = re.sub(r'\bopnd\b', 'opnd_f', tail)
    if field:                                               # a LUT with a field step has three sources: `d` is not read
        head = replaced(head, (("  input [S*5-1:0] ff, ", "  input [S*18-1:0] fw,\n  input [S*5-1:0] ff, "),
                               ("maschera(op[s*5 +: 5]) : 4'b0;", "maschera(op[s*5 +: 5]) & {fw[s*18+16 +: 2] == 2'd0, 3'b111} : 4'b0;")))
        head += LANE_FIELD
    if late:
        head += LATE.replace('@x', 'opnd_f' if field else 'opnd')
    with open(os.path.join(folder, 'corsia.v'), 'w', encoding='utf-8') as f:
        f.write(head + mark + tail)


# -------------------------------------------------------------------------------------------------------- the circuits of the machine, for `space.py`
HOST = (                                                    # the port of the host stays 64 bits wide: bits 71:64 of a word go first, with bit 17 of the address
    ('input  logic [71:0] h_wd,', 'input  logic [63:0] h_wd,'),
    ("    if (h_v && h_we && h_sp == 2'd2) im[h_off[PB-1:0]] <= h_wd;", "    if (h_v && h_we && h_sp == 2'd2 && h_off[17]) high <= h_wd[7:0];\n"
     "    if (h_v && h_we && h_sp == 2'd2 && !h_off[17]) im[h_off[PB-1:0]] <= {high, h_wd};\n    q_high <= h_off[17];"),
    ('  logic [71:0] im_q;\n', '  logic [71:0] im_q;\n  logic [7:0]  high;\n  logic        q_high;\n'),
    ("2'd2: h_rd = im_q[63:0];", "2'd2: h_rd = q_high ? {56'b0, im_q[71:64]} : im_q[63:0];"))
LANE5_HEAD = '''  // ---------------------------------------------------------------- the field step, cycle t+2. Word: 18:15 rot, 14:11 w - 1, 10:7 pos; which source: 6:5, or for a
  // LUT its code, 25 a, 26 b, 27 c; 4:1 the bit of c that a MUX looks at. A LUT with a step has no source d, and keeps 6:2 for its function
  logic [1:0]  w0 [S], w1 [S];
  logic [3:0]  r0 [S], r1 [S], n0 [S], z0 [S], t0 [S], t1 [S];
  logic [15:0] m1 [S];
  logic [16:0] opnd_f [NP], opnd_s [NP];
  logic [4:0]  op1_s [S];
  logic [11:0] rd1_s [S], a1_s [S], b1_s [S], c1_s [S];
  logic [15:0] fn1_s [S];
  logic [S-1:0] v1_s;
  always_ff @(posedge clk) begin
    for (int s = 0; s < S; s++) begin
      w0[s] <= (head[s][71:67] == 5'd25) ? 2'd1 : (head[s][71:67] == 5'd26) ? 2'd2 : (head[s][71:67] == 5'd27) ? 2'd3 : (head[s][71:67] == 5'd30) ? 2'd0 : head[s][6:5];
      {r0[s], n0[s], z0[s]} <= head[s][18:7]; t0[s] <= head[s][4:1];
      w1[s] <= w0[s]; r1[s] <= r0[s]; m1[s] <= (16'hFFFF >> (4'd15 - n0[s])) << z0[s]; t1[s] <= (op0[s] == 5'd20) ? t0[s] : 4'd0;
      op1_s[s] <= op1[s]; rd1_s[s] <= rd1[s]; a1_s[s] <= a1[s]; b1_s[s] <= b1[s]; c1_s[s] <= c1[s]; fn1_s[s] <= fn1[s];
    end
    v1_s <= v1;
    for (int p = 0; p < NP; p++) opnd_s[p] <= opnd_f[p];
  end
  always_comb
    for (int s = 0; s < S; s++) begin : step
      logic [15:0] fx, ft, cb;
      for (int e = 0; e < 4; e++) opnd_f[s*4+e] = opnd[s*4+e];
      fx = (w1[s] == 2'd1) ? opnd[s*4][15:0] : (w1[s] == 2'd2) ? opnd[s*4+1][15:0] : opnd[s*4+2][15:0];
      ft = 16'({fx, fx} >> r1[s]) & m1[s];
      cb = opnd[s*4+2][15:0] >> t1[s];
      if (op1[s] == 5'd20) opnd_f[s*4+2][0] = cb[0];
      if (w1[s] == 2'd1) opnd_f[s*4] = {1'b0, ft};
      if (w1[s] == 2'd2) opnd_f[s*4+1] = {1'b0, ft};
      if (w1[s] == 2'd3) opnd_f[s*4+2] = {1'b0, ft};
    end

'''


def write_machine(folder, rtl, lane):
    """the core with the field step and the ALU at t + 2, with the host port of today, from the folder `rtl`; and the lane of `lane` (fnx5_lane.sv) with the step and the ALU
    at t + 3, if there is one"""
    global RTL
    old, RTL = RTL, rtl
    try:
        write(folder, True, 2)
    finally:
        RTL = old
    name = os.path.join(folder, 'fnx4_core.sv')
    text = replaced(read(name), HOST)
    with open(name, 'w', encoding='utf-8') as f:
        f.write(text)
    if not lane:
        return
    text = replaced(read(lane), (('localparam int K = LF - 2; ', 'localparam int K = LF - 3; '), ("5'd3, 5'd5, 5'd20: fields = 4'b0111;", "5'd3, 5'd5, 5'd20, 5'd25, 5'd26, 5'd27: fields = 4'b0111;"),
                                  ('op0[s] <= head[s][71:67];', "op0[s] <= (head[s][71:67] inside {5'd25, 5'd26, 5'd27}) ? 5'd30 : head[s][71:67];"), ('LF < 4 ||', 'LF != 4 ||')))
    start = '  // ---------------------------------------------------------------- ALU, cycle t+2'
    end = '  // ---------------------------------------------------------------- queue of the XSENDs'
    if text.count(start) != 1 or text.count(end) != 1:
        raise SystemExit('the lane has changed')
    head, rest = text.split(start)
    alu, tail = rest.split(end)
    alu = re.sub(r'\b(opnd|op1|rd1|a1|b1|c1|fn1|v1)\b', r'\1_s', alu)
    with open(os.path.join(folder, 'fnx5_lane.sv'), 'w', encoding='utf-8') as f:
        f.write(head + LANE5_HEAD + start + alu + end + tail)
