// as firtool writes it: PE of a systolic array with two dataflows, float recoded helpers, memory wrapped, RANDOMIZE blocks
`ifndef RANDOM
`define RANDOM $random
`endif
`ifndef SYNTHESIS
`define ENABLE_INITIAL_REG_
`endif
module mem_64x32(input [5:0] R0_addr, input R0_en, R0_clk, output [31:0] R0_data, input [5:0] W0_addr, input W0_en, W0_clk, input [31:0] W0_data, input [3:0] W0_mask);
  reg [31:0] Memory[0:63]; reg _R0_en_d0; reg [5:0] _R0_addr_d0;
  always @(posedge R0_clk) begin _R0_en_d0 <= R0_en; _R0_addr_d0 <= R0_addr; end
  always @(posedge W0_clk) begin
    if (W0_en & W0_mask[0]) Memory[W0_addr][32'h0 +: 8] <= W0_data[7:0];
    if (W0_en & W0_mask[1]) Memory[W0_addr][32'h8 +: 8] <= W0_data[15:8];
    if (W0_en & W0_mask[2]) Memory[W0_addr][32'h10 +: 8] <= W0_data[23:16];
    if (W0_en & W0_mask[3]) Memory[W0_addr][32'h18 +: 8] <= W0_data[31:24];
  end
  assign R0_data = _R0_en_d0 ? Memory[_R0_addr_d0] : 32'bx;
endmodule
module ClockGate(input clock, io_en, io_te, output io_out); reg en_latched /*verilator clock_enable*/; always @(*) if (!clock) en_latched = io_en | io_te; assign io_out = en_latched & clock; endmodule
module Queue4(input clock, reset, output io_enq_ready, input io_enq_valid, input [31:0] io_enq_bits, input io_deq_ready, output io_deq_valid, output [31:0] io_deq_bits, output [2:0] io_count);
  reg [1:0] wrap, wrap_1; reg maybe_full; wire ptr_match = wrap == wrap_1; wire empty = ptr_match & ~maybe_full; wire full = ptr_match & maybe_full; wire do_enq = ~full & io_enq_valid; wire do_deq = io_deq_ready & ~empty;
  reg [31:0] ram [0:3]; always @(posedge clock) if (do_enq) ram[wrap] <= io_enq_bits;
  always @(posedge clock) begin if (reset) begin wrap <= 2'h0; wrap_1 <= 2'h0; maybe_full <= 1'h0; end else begin if (do_enq) wrap <= wrap + 2'h1; if (do_deq) wrap_1 <= wrap_1 + 2'h1; if (~(do_enq == do_deq)) maybe_full <= do_enq; end end
  assign io_enq_ready = ~full; assign io_deq_valid = ~empty; assign io_deq_bits = ram[wrap_1]; assign io_count = {maybe_full & ptr_match, wrap - wrap_1};
endmodule
module PE(input clock, input [7:0] io_in_a, input [19:0] io_in_b, io_in_d, output [7:0] io_out_a, output [19:0] io_out_b, io_out_c, input io_ctl_df, io_ctl_prop, input [4:0] io_ctl_shift, output [4:0] io_out_shift, input io_v);
  reg [31:0] c1, c2; reg last_s; wire flip = last_s != io_ctl_prop; wire [4:0] shift_offset = flip ? io_ctl_shift : 5'h0;
  wire [15:0] _p = {{8{io_in_a[7]}}, io_in_a} * {{8{io_in_b[7]}}, io_in_b[7:0]}; wire _GEN = ~io_ctl_df;
  wire [31:0] _sel = io_ctl_prop ? c1 : c2; wire [31:0] _pt = shift_offset == 5'h0 ? 32'h0 : {31'h0, _sel[shift_offset - 5'h1]};
  wire [31:0] _zr = shift_offset <= 5'h1 ? 32'h0 : (_sel & (32'h1 << shift_offset - 5'h1) - 32'h1); wire [31:0] _x = $signed($signed(_sel) >>> shift_offset); wire [31:0] _r = _x + {31'h0, _pt[0] & ((|_zr) | _x[0])};
  assign io_out_c = _GEN ? (($signed(_r) > 32'sh7FFFF) ? 20'h7FFFF : ($signed(_r) < -32'sh80000) ? 20'h80000 : _r[19:0]) : (io_ctl_prop ? c1[19:0] : c2[19:0]);
  assign io_out_b = _GEN ? io_in_b : 20'(io_in_b + {{4{_p[15]}}, _p}); assign io_out_a = io_in_a; assign io_out_shift = io_ctl_shift;
  always @(posedge clock) begin
    if (io_v) begin last_s <= io_ctl_prop; if (_GEN) begin if (io_ctl_prop) begin c1 <= {{12{io_in_d[19]}}, io_in_d}; c2 <= c2 + {{16{_p[15]}}, _p}; end else begin c2 <= {{12{io_in_d[19]}}, io_in_d}; c1 <= c1 + {{16{_p[15]}}, _p}; end end
      else if (io_ctl_prop) c1 <= {{12{io_in_d[19]}}, io_in_d}; else c2 <= {{12{io_in_d[19]}}, io_in_d}; end
  end
`ifdef ENABLE_INITIAL_REG_
  `ifdef FIRRTL_BEFORE_INITIAL
  `FIRRTL_BEFORE_INITIAL
  `endif
  `ifdef RANDOMIZE_REG_INIT
  logic [31:0] _RANDOM[0:2];
  `endif
  initial begin `ifdef RANDOMIZE_REG_INIT
    for (logic [1:0] i = 2'h0; i < 2'h3; i += 2'h1) begin _RANDOM[i] = `RANDOM; end c1 = _RANDOM[2'h0]; c2 = _RANDOM[2'h1]; last_s = _RANDOM[2'h2][0];
  `endif end
`endif
endmodule
module d01(input clock, reset, input io_v, input [31:0] io_a, input [79:0] io_d, input io_df, io_prop, input [4:0] io_sh, input io_r, output [31:0] io_o, output io_ov, output io_er, input [2:0] io_op, output [15:0] io_t);
  wire g; ClockGate cg(.clock(clock), .io_en(io_v | reset), .io_te(1'b0), .io_out(g)); wire [7:0] a [0:3][0:4]; wire [19:0] b [0:4][0:3]; wire [19:0] c [0:3][0:3]; wire [19:0] dd [0:4][0:3]; wire [4:0] sh [0:4][0:3];
  genvar i, j; generate for (i = 0; i < 4; i = i + 1) begin : row assign a[i][0] = io_a[8*i+:8]; assign b[0][i] = 20'h0; assign dd[0][i] = io_d[20*i+:20]; assign sh[0][i] = io_sh; for (j = 0; j < 4; j = j + 1) begin : col
    PE pe(.clock(g), .io_in_a(a[i][j]), .io_in_b(b[i][j]), .io_in_d(dd[i][j]), .io_out_a(a[i][j+1]), .io_out_b(b[i+1][j]), .io_out_c(c[i][j]), .io_ctl_df(io_df), .io_ctl_prop(io_prop), .io_ctl_shift(sh[i][j]), .io_out_shift(sh[i+1][j]), .io_v(1'b1)); assign dd[i+1][j] = c[i][j]; end end endgenerate
  reg [5:0] wp, rp; wire [31:0] rd; wire qr;
  always @(posedge clock) if (reset) begin wp <= 6'h0; rp <= 6'h0; end else begin if (io_v) wp <= wp + 6'h1; if (qr) rp <= rp + 6'h1; end
  mem_64x32 m(.R0_addr(rp), .R0_en(qr), .R0_clk(clock), .R0_data(rd), .W0_addr(wp), .W0_en(io_v), .W0_clk(clock), .W0_data({c[3][3][15:0], c[3][0][15:0]}), .W0_mask({2'h3, {2{io_op[0]}}}));
  reg qv; always @(posedge clock) qv <= qr & ~reset; wire [2:0] cnt; Queue4 q(.clock(clock), .reset(reset), .io_enq_ready(qr), .io_enq_valid(qv), .io_enq_bits(rd), .io_deq_ready(io_r), .io_deq_valid(io_ov), .io_deq_bits(io_o), .io_count(cnt)); assign io_er = qr;
  wire [7:0][15:0] _GEN_0 = {{b[4][0][15:0]}, {b[4][1][15:0]}, {b[4][2][15:0]}, {b[4][3][15:0]}, {{13'h0, cnt}}, {16'hBEEF}, {c[0][0][15:0]}, {b[4][0][19:4]}}; assign io_t = _GEN_0[io_op];
endmodule
