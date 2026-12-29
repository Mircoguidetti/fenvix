// systolic array, TPU style, weight stationary
package tpu_pkg;
  parameter int DW = 8;
  parameter int AW = 32;
  typedef logic signed [DW-1:0] data_t;
  typedef logic signed [AW-1:0] acc_t;
  typedef struct packed { logic valid; logic load; data_t d; } north_t;
  typedef enum logic [2:0] {IDLE, LOADW, FEED, DRAIN, DONE} state_e;
  function automatic data_t sat8(input acc_t x, input logic [4:0] sh);
    acc_t r;
    r = (x + (sh == 0 ? 32'sd0 : (32'sd1 <<< (sh - 5'd1)))) >>> sh;
    if (r > 32'sd127) return 8'sd127;
    else if (r < -32'sd128) return -8'sd128;
    return data_t'(r);
  endfunction
endpackage

module pe import tpu_pkg::*; #(parameter bit REG_W = 1)(
  input  logic clk, rst_n, en,
  input  logic load,
  input  data_t a_i, output data_t a_o,
  input  data_t w_i, output data_t w_o,
  input  acc_t  s_i, output acc_t  s_o);
  data_t w_q;
  logic signed [2*DW-1:0] p;
  assign p = a_i * w_q;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin a_o <= '0; s_o <= '0; w_q <= '0; end
    else begin
      if (load) w_q <= w_i;
      if (en) begin a_o <= a_i; s_o <= s_i + acc_t'(p); end
    end
  assign w_o = w_q;
endmodule

module array import tpu_pkg::*; #(parameter int R = 4, C = 4)(
  input logic clk, rst_n, en, load,
  input  data_t [R-1:0] a, input data_t [C-1:0] w, output acc_t [C-1:0] s);
  data_t h [R-1:0][C:0];
  data_t v [R:0][C-1:0];
  acc_t  t [R:0][C-1:0];
  for (genvar r = 0; r < R; r++) begin : gr
    // skew
    if (r == 0) assign h[r][0] = a[r];
    else begin : sk
      data_t [r-1:0] d;
      always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) d <= '0; else if (en) d <= {d, a[r]};
      assign h[r][0] = d[r-1];
    end
    for (genvar c = 0; c < C; c++) begin : gc
      pe u_pe(.clk, .rst_n, .en, .load, .a_i(h[r][c]), .a_o(h[r][c+1]), .w_i(v[r][c]), .w_o(v[r+1][c]), .s_i(t[r][c]), .s_o(t[r+1][c]));
    end
  end
  for (genvar c = 0; c < C; c++) begin : gt
    assign v[0][c] = w[c];
    assign t[0][c] = '0;
    assign s[c] = t[R][c];
  end
endmodule

module a1 import tpu_pkg::*; #(parameter int N = 4)(
  input logic clk, rst_n, start,
  input logic [N*DW-1:0] din, input logic in_valid, output logic in_ready,
  input logic [4:0] shift, input logic [7:0] len,
  output logic [N*DW-1:0] dout, output logic out_valid, output logic done);
  state_e st, nx;
  logic [7:0] cnt; logic en;
  acc_t [N-1:0] s;
  always_comb begin
    nx = st; in_ready = 1'b0; en = 1'b0; done = 1'b0;
    unique case (st)
      IDLE: if (start) nx = LOADW;
      LOADW: begin in_ready = 1; if (in_valid && cnt == N-1) nx = FEED; end
      FEED: begin in_ready = 1; en = in_valid; if (in_valid && cnt == len) nx = DRAIN; end
      DRAIN: begin en = 1; if (cnt == 2*N) nx = DONE; end
      DONE: begin done = 1; nx = IDLE; end
      default: nx = IDLE;
    endcase
  end
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin st <= IDLE; cnt <= '0; end
    else begin
      st <= nx;
      if (st != nx) cnt <= '0;
      else if (en || (in_valid && in_ready)) cnt <= cnt + 8'd1;
    end
  array #(.R(N), .C(N)) u_arr(.clk, .rst_n, .en, .load(st == LOADW && in_valid), .a(st == FEED ? din : '0), .w(din), .s);
  logic [2*N-1:0] vp;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin vp <= '0; dout <= '0; end
    else begin
      if (en) vp <= {vp[2*N-2:0], st == FEED};
      for (int i = 0; i < N; i++) dout[i*DW +: DW] <= sat8(s[i], shift);
    end
  assign out_valid = vp[2*N-1];
endmodule
// lzc from the well known style, FP add/mul with parameters
package fp_pkg;
  typedef struct packed { int unsigned EXP; int unsigned MAN; } fmt_t;
  typedef enum logic [1:0] { BF16 = 0, FP16 = 1, TF32 = 2 } fmt_e;
  localparam fmt_t [0:2] FMTS = '{ '{8,7}, '{5,10}, '{8,10} };
  function automatic int unsigned width(fmt_e f); return FMTS[f].EXP + FMTS[f].MAN + 1; endfunction
  function automatic int unsigned bias(fmt_e f); return unsigned'(2**(FMTS[f].EXP-1)-1); endfunction
  typedef struct packed { logic nv, dz, of, uf, nx; } flags_t;
  typedef enum logic [2:0] { RNE='0, RTZ, RDN, RUP, RMM } rm_e;
endpackage
module lzc #(parameter int unsigned WIDTH = 2, parameter bit MODE = 1'b0, parameter int unsigned CW = WIDTH > 1 ? $clog2(WIDTH) : 1)(
  input logic [WIDTH-1:0] in_i, output logic [CW-1:0] cnt_o, output logic empty_o);
  if (WIDTH == 1) begin : g1
    assign cnt_o[0] = !in_i[0]; assign empty_o = !in_i[0];
  end else begin : g_lzc
    localparam int unsigned NL = $clog2(WIDTH);
    logic [WIDTH-1:0][NL-1:0] index_lut;
    logic [2**NL-1:0] sel_nodes;
    logic [2**NL-1:0][NL-1:0] index_nodes;
    logic [WIDTH-1:0] in_tmp;
    always_comb begin : flip
      for (int unsigned i = 0; i < WIDTH; i++) in_tmp[i] = MODE ? in_i[WIDTH-1-i] : in_i[i];
    end
    for (genvar j = 0; unsigned'(j) < WIDTH; j++) begin : g_l assign index_lut[j] = (NL)'(unsigned'(j)); end
    for (genvar level = 0; unsigned'(level) < NL; level++) begin : g_levels
      if (unsigned'(level) == NL - 1) begin : g_last
        for (genvar k = 0; k < 2**level; k++) begin : gl
          if (unsigned'(k) * 2 < WIDTH - 1) begin : a
            assign sel_nodes[2**level-1+k] = in_tmp[k*2] | in_tmp[k*2+1];
            assign index_nodes[2**level-1+k] = (in_tmp[k*2] == 1'b1) ? index_lut[k*2] : index_lut[k*2+1];
          end
          if (unsigned'(k) * 2 == WIDTH - 1) begin : b
            assign sel_nodes[2**level-1+k] = in_tmp[k*2];
            assign index_nodes[2**level-1+k] = index_lut[k*2];
          end
          if (unsigned'(k) * 2 > WIDTH - 1) begin : c
            assign sel_nodes[2**level-1+k] = 1'b0;
            assign index_nodes[2**level-1+k] = '0;
          end
        end
      end else begin : g_n
        for (genvar l = 0; l < 2**level; l++) begin : gl
          assign sel_nodes[2**level-1+l] = sel_nodes[2**(level+1)-1+l*2] | sel_nodes[2**(level+1)-1+l*2+1];
          assign index_nodes[2**level-1+l] = (sel_nodes[2**(level+1)-1+l*2] == 1'b1) ? index_nodes[2**(level+1)-1+l*2] : index_nodes[2**(level+1)-1+l*2+1];
        end
      end
    end
    assign cnt_o = NL > 0 ? index_nodes[0] : '0;
    assign empty_o = NL > 0 ? ~sel_nodes[0] : ~(|in_i);
  end
endmodule
module fma import fp_pkg::*; #(parameter fmt_e F = BF16, localparam int unsigned W = width(F))(
  input logic clk_i, rst_ni, input logic [2:0][W-1:0] operands_i, input rm_e rnd_i, input logic vld_i, input logic [1:0] neg_i,
  output logic [W-1:0] result_o, output flags_t flags_o, output logic vld_o);
  localparam int unsigned E = FMTS[F].EXP, M = FMTS[F].MAN, P = M+1, B = bias(F);
  typedef struct packed { logic sign; logic [E-1:0] exponent; logic [M-1:0] mantissa; } fp_t;
  fp_t a, b, c;
  assign {c, b, a} = operands_i;
  logic a0,b0,c0,ai,bi,ci,an,bn,cn;
  assign {a0,b0,c0} = {a.exponent=='0, b.exponent=='0, c.exponent=='0};
  assign ai = &a.exponent && a.mantissa=='0, bi = &b.exponent && b.mantissa=='0, ci = &c.exponent && c.mantissa=='0;
  assign an = &a.exponent && |a.mantissa, bn = &b.exponent && |b.mantissa, cn = &c.exponent && |c.mantissa;
  logic signed [E+1:0] ep, ec, ediff, emax;
  logic [2*P-1:0] mp; logic sp, sc;
  assign sp = a.sign ^ b.sign ^ neg_i[0]; assign sc = c.sign ^ neg_i[1];
  assign mp = {~a0, a.mantissa} * {~b0, b.mantissa};
  assign ep = (a0|b0) ? 2 - signed'({1'b0, (E+1)'(B)}) : signed'(a.exponent + a0 + b.exponent + b0 - signed'((E+2)'(B)) + 1);
  assign ec = signed'({1'b0, c.exponent}) + signed'({1'b0, c0});
  assign ediff = ec - ep;
  assign emax = ediff > 0 ? ec : ep;
  localparam int unsigned SW = 3*P+4;
  logic [$clog2(SW+1)-1:0] sh; logic [SW-1:0] ma, mb; logic [P-1:0] stk;
  logic signed [E+1:0] t0;
  always_comb begin
    t0 = $signed(P) + 3 - ediff;
    if (ediff <= -signed'((E+2)'(2*P+1))) sh = SW; else if (ediff <= signed'((E+2)'(P+2))) sh = unsigned'(t0); else sh = 0;
  end
  assign ma = mp << 2;
  assign {mb, stk} = {{~c0, c.mantissa}, {SW{1'b0}}} >> sh;
  logic es; assign es = sp ^ sc;
  logic [SW:0] sraw; logic [SW-1:0] sum; logic fs;
  assign sraw = es ? {1'b0,ma} - {1'b0,mb} - (|stk) : {1'b0,ma} + mb;
  assign sum = es && sraw[SW] ? -sraw[SW-1:0] : sraw[SW-1:0];
  assign fs = es && (sraw[SW] == sp) ? 1'b1 : es ? 1'b0 : sp;
  // stage
  typedef struct packed { logic v; logic [SW-1:0] sum; logic s; logic signed [E+1:0] e; rm_e rm; logic nan, inf, infs, nv; logic st; } pipe_t;
  pipe_t q;
  always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) q <= '0; else begin
    q.v <= vld_i;
    if (vld_i) q <= '{v:1'b1, sum:sum, s:fs, e:emax, rm:rnd_i, nan: an|bn|cn|(ai&b0)|(bi&a0)|((ai|bi)&ci&es), inf: ai|bi|ci, infs: (ai|bi)?sp:sc, nv:(ai&b0)|(bi&a0)|((ai|bi)&ci&es), st:|stk};
  end
  logic [$clog2(SW)-1:0] lz; logic z;
  lzc #(.WIDTH(SW), .MODE(1'b1)) i_lzc(.in_i(q.sum), .cnt_o(lz), .empty_o(z));
  logic [SW-1:0] nm; logic signed [E+2:0] en; logic [E-1:0] fe; logic [M-1:0] fm; logic g, s, up;
  always_comb begin
    en = q.e + signed'((E+3)'(P)) - signed'({1'b0, lz}) + 2;
    nm = q.sum << lz;
    if (en <= 0) begin nm = nm >> unsigned'(1 - en); en = 0; end
    fm = nm[SW-2 -: M]; g = nm[SW-2-M]; s = |nm[SW-3-M:0] | q.st;
    unique case (q.rm)
      RNE: unique case ({g,s}) 2'b00,2'b01: up = 1'b0; 2'b10: up = fm[0]; 2'b11: up = 1'b1; default: up = 'x; endcase
      RTZ: up = 0; RDN: up = (g|s) & q.s; RUP: up = (g|s) & ~q.s; RMM: up = g;
      default: up = 1'b0;
    endcase
    fe = en[E-1:0];
    {fe, fm} = {fe, fm} + up;
  end
  always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) begin result_o <= '0; flags_o <= '0; vld_o <= '0; end else begin
    vld_o <= q.v; 
    if (q.v) begin
      flags_o <= '{nv:q.nv, nx:(g|s)&~q.inf&~q.nan, uf: fe==0 && (g|s), of: &fe & ~q.inf & ~q.nan, default:'0};
      result_o <= q.nan ? {1'b0,{E{1'b1}},1'b1,{(M-1){1'b0}}} : q.inf ? {q.infs,{E{1'b1}},{M{1'b0}}} : z ? {q.s,{(E+M){1'b0}}} : {q.s, fe, fm};
    end
  end
endmodule
module b1 import fp_pkg::*; (input logic clk_i, rst_ni, input logic [2:0][18:0] op, input logic [2:0] rm, input logic v, input logic [1:0] neg, output logic [15:0] r0, r1, output logic [18:0] r2, output flags_t [2:0] f, output logic [2:0] vo);
  fma #(.F(BF16)) u0(.clk_i, .rst_ni, .operands_i({op[2][15:0],op[1][15:0],op[0][15:0]}), .rnd_i(rm_e'(rm)), .vld_i(v), .neg_i(neg), .result_o(r0), .flags_o(f[0]), .vld_o(vo[0]));
  fma #(.F(FP16)) u1(.clk_i, .rst_ni, .operands_i({op[2][15:0],op[1][15:0],op[0][15:0]}), .rnd_i(rm_e'(rm)), .vld_i(v), .neg_i(neg), .result_o(r1), .flags_o(f[1]), .vld_o(vo[1]));
  fma #(.F(TF32)) u2(.clk_i, .rst_ni, .operands_i(op), .rnd_i(rm_e'(rm)), .vld_i(v), .neg_i(neg), .result_o(r2), .flags_o(f[2]), .vld_o(vo[2]));
endmodule
// OpenTitan/regtool style + PeakRDL style
package reg_pkg;
  typedef enum logic [2:0] { SwAccessRW = 3'd0, SwAccessRO, SwAccessWO, SwAccessW1C, SwAccessW1S, SwAccessW0C, SwAccessRC } sw_access_e;
  typedef struct packed { struct packed { logic q; logic qe; } en; struct packed { logic [15:0] q; } base; } ctrl_reg_t;
  typedef struct packed { ctrl_reg_t [3:0] ch; struct packed { logic [7:0] q; logic qe; } intr; } reg2hw_t;
  typedef struct packed { struct packed { logic [7:0] d; logic de; } intr; struct packed { logic [31:0] d; } perf; } hw2reg_t;
  parameter logic [5:0] CTRL_OFF [4] = '{6'h0, 6'h4, 6'h8, 6'hc};
  parameter logic [5:0] INTR_OFF = 6'h10, PERF_OFF = 6'h14, SCR_OFF = 6'h18;
  parameter logic [3:0] PERMIT [7] = '{4'b0111,4'b0111,4'b0111,4'b0111,4'b0001,4'b1111,4'b1111};
endpackage
module prim_subreg_arb import reg_pkg::*; #(parameter int DW = 32, parameter sw_access_e SwAccess = SwAccessRW)(input we, input [DW-1:0] wd, input de, input [DW-1:0] d, input [DW-1:0] q, output logic wr_en, output logic [DW-1:0] wr_data);
  if (SwAccess inside {SwAccessRW, SwAccessWO}) begin : gen_w
    assign wr_en = we | de; assign wr_data = (we == 1'b1) ? wd : d; logic [DW-1:0] unused_q_wo; assign unused_q_wo = q;
  end else if (SwAccess == SwAccessRO) begin : gen_ro
    assign wr_en = de; assign wr_data = d;
  end else if (SwAccess == SwAccessW1S) begin : gen_w1s
    assign wr_en = we | de; assign wr_data = (de ? d : q) | (we ? wd : '0);
  end else if (SwAccess == SwAccessW1C) begin : gen_w1c
    assign wr_en = we | de; assign wr_data = (de ? d : q) & (we ? ~wd : '1);
  end else begin : gen_x assign wr_en = de; assign wr_data = d; end
endmodule
module prim_subreg import reg_pkg::*; #(parameter int DW = 32, parameter sw_access_e SwAccess = SwAccessRW, parameter logic [DW-1:0] RESVAL = '0, parameter bit Mubi = 1'b0)(input clk_i, input rst_ni, input we, input [DW-1:0] wd, input de, input [DW-1:0] d, output logic qe, output logic [DW-1:0] q, output logic [DW-1:0] ds, output logic [DW-1:0] qs);
  logic wr_en; logic [DW-1:0] wr_data;
  prim_subreg_arb #(.DW(DW), .SwAccess(SwAccess)) wr_en_data_arb(.we, .wd, .de, .d, .q, .wr_en, .wr_data);
  always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) q <= RESVAL; else if (wr_en) q <= wr_data;
  always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) qe <= 1'b0; else qe <= we;
  assign ds = wr_en ? wr_data : qs; assign qs = q;
endmodule
module d1 import reg_pkg::*; (input clk_i, input rst_ni, input logic req, we, input logic [5:0] addr, input logic [31:0] wdata, input logic [3:0] be, output logic [31:0] rdata, output logic err, output reg2hw_t reg2hw, input hw2reg_t hw2reg, output logic intr_o);
  logic [6:0] hit; logic wr_err, miss; logic reg_we, reg_re; logic [31:0] scr_qs, perf_qs; logic [7:0] intr_qs; logic [3:0][31:0] ch_qs; logic [31:0] rnext;
  assign reg_we = req & we & ~err; assign reg_re = req & ~we & ~err;
  always_comb begin hit = '0;
    for (int i = 0; i < 4; i++) hit[i] = addr == CTRL_OFF[i];
    hit[4] = addr == INTR_OFF; hit[5] = (addr == PERF_OFF); hit[6] = addr == SCR_OFF; end
  assign miss = req ? ~|hit : 1'b0;
  always_comb begin wr_err = 0; foreach (PERMIT[i]) wr_err |= hit[i] & |(PERMIT[i] & ~be); wr_err &= we & req; end
  assign err = miss | wr_err;
  for (genvar i = 0; i < 4; i++) begin : g_ch
    logic f; assign ch_qs[i][31:17] = '0;
    prim_subreg #(.DW(1), .RESVAL(1'(i == 2))) u_en(.clk_i, .rst_ni, .we(hit[i] & reg_we), .wd(wdata[0]), .de(1'b0), .d('0), .qe(reg2hw.ch[i].en.qe), .q(reg2hw.ch[i].en.q), .ds(), .qs(ch_qs[i][0]));
    prim_subreg #(.DW(16), .RESVAL(16'(i * 'h1111))) u_base(.clk_i, .rst_ni, .we(hit[i] & reg_we), .wd(wdata[16:1]), .de(1'b0), .d('0), .qe(), .q(reg2hw.ch[i].base.q), .ds(), .qs(ch_qs[i][16:1]));
  end
  prim_subreg #(.DW(8), .SwAccess(SwAccessW1C)) u_i(.clk_i, .rst_ni, .we(hit[4] & reg_we), .wd(wdata[7:0]), .de(hw2reg.intr.de), .d(hw2reg.intr.d), .qe(reg2hw.intr.qe), .q(reg2hw.intr.q), .ds(), .qs(intr_qs));
  prim_subreg #(.DW(32), .SwAccess(SwAccessRO)) u_p(.clk_i, .rst_ni, .we(1'b0), .wd('0), .de(1'b1), .d(hw2reg.perf.d), .qe(), .q(), .ds(), .qs(perf_qs));
  for (genvar b = 0; b < 4; b++) prim_subreg #(.DW(8), .SwAccess(SwAccessW1S), .RESVAL(8'hA5 ^ 8'(b))) u_s(.clk_i, .rst_ni, .we(hit[6] & reg_we), .wd(wdata[b*8+:8]), .de('0), .d('0), .qe(), .q(), .ds(), .qs(scr_qs[b*8+:8]));
  always_comb begin rnext = '0;
    unique case (1'b1)
      hit[0], hit[1], hit[2], hit[3]: for (int i = 0; i < 4; i++) if (hit[i]) rnext |= ch_qs[i];
      hit[4]: rnext[7:0] = intr_qs; hit[5]: rnext = perf_qs; hit[6]: rnext = scr_qs;
      default: rnext = '1;
    endcase end
  assign rdata = reg_re ? rnext : 32'hffff_ffff; assign intr_o = |reg2hw.intr.q;
endmodule
// two clocks async fifo, clock gating with latch, scan, reset sync
module sync2 #(parameter int W = 1, STAGES = 2, parameter logic [W-1:0] R = '0)(input logic clk, rst_n, input logic [W-1:0] d, output logic [W-1:0] q);
  (* ASYNC_REG = "TRUE" *) logic [STAGES-1:0][W-1:0] s;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= {STAGES{R}}; else s <= {s[STAGES-2:0], d};
  assign q = s[STAGES-1];
endmodule
module cg(input logic clk, en, te, output logic gclk);
  logic l; always_latch if (!clk) l = en | te; assign gclk = clk & l;
endmodule
module rst_sync(input logic clk, arst_n, scan_mode, scan_rst_n, output logic rst_n);
  logic [2:0] r; always_ff @(posedge clk or negedge arst_n) if (!arst_n) r <= '0; else r <= {r[1:0], 1'b1};
  assign rst_n = scan_mode ? scan_rst_n : r[2];
endmodule
module afifo #(parameter int W = 16, A = 3)(input logic wclk, wrst_n, winc, input logic [W-1:0] wdata, output logic wfull, input logic rclk, rrst_n, rinc, output logic [W-1:0] rdata, output logic rempty, output logic [A:0] wlevel);
  logic [W-1:0] mem [0:(1<<A)-1]; logic [A:0] wb, wg, rb, rg, wq, rq;
  wire [A:0] wbn = wb + (A+1)'(winc & ~wfull); wire [A:0] wgn = (wbn >> 1) ^ wbn; wire [A:0] rbn = rb + (rinc & ~rempty); wire [A:0] rgn = (rbn >> 1) ^ rbn;
  always_ff @(posedge wclk) if (winc && !wfull) mem[wb[A-1:0]] <= wdata;
  always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) begin wb <= 0; wg <= 0; wfull <= 0; end else begin wb <= wbn; wg <= wgn; wfull <= wgn == {~rq[A:A-1], rq[A-2:0]}; end
  always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin rb <= 0; rg <= 0; rempty <= 1; end else begin rb <= rbn; rg <= rgn; rempty <= rgn == wq; end
  sync2 #(A+1) u0(.clk(wclk), .rst_n(wrst_n), .d(rg), .q(rq)); sync2 #(.W(A+1)) u1(.clk(rclk), .rst_n(rrst_n), .d(wg), .q(wq));
  assign rdata = mem[rb[A-1:0]];
  function automatic logic [A:0] g2b(input logic [A:0] g); for (int i = 0; i <= A; i++) g2b[i] = ^(g >> i); endfunction
  assign wlevel = wb - g2b(rq);
endmodule
module d3(input logic clk_a, clk_b, arst_n, en_a, te, scan_mode, scan_rst_n, input logic [15:0] d, input logic v, r, output logic [15:0] q, output logic full, empty, output logic [3:0] lvl, output logic [15:0] acc, output logic [7:0] ga);
  logic ra, rb, gc; rst_sync ua(clk_a, arst_n, scan_mode, scan_rst_n, ra); rst_sync ub(.clk(clk_b), .rst_n(rb), .*);
  cg uc(.clk(clk_a), .en(en_a), .te, .gclk(gc));
  always_ff @(posedge gc or negedge ra) if (!ra) ga <= '0; else ga <= ga + 1'b1;
  afifo f(.wclk(clk_a), .wrst_n(ra), .winc(v), .wdata(d ^ {2{ga}}), .wfull(full), .rclk(clk_b), .rrst_n(rb), .rinc(r), .rdata(q), .rempty(empty), .wlevel(lvl));
  always_ff @(posedge clk_b or negedge rb) if (!rb) acc <= '0; else if (r && !empty) acc <= acc + q;
endmodule
module soc import reg_pkg::*, tpu_pkg::*; (input logic clk, clk_mem, rst_n, te, scan_mode, scan_rst_n,
  input logic req, we, input logic [5:0] addr, input logic [31:0] wdata, input logic [3:0] be, output logic [31:0] rdata, output logic err, irq,
  input logic mv, input logic [31:0] md, output logic mrdy, output logic [31:0] res, output logic rv, input logic rr, output logic [15:0] tail);
  reg2hw_t r; hw2reg_t h; logic done, iv, ir, full, empty; logic [31:0] din, dout; logic ov; logic [31:0] perf; logic rc, rm, g;
  rst_sync rs0(.clk(clk), .arst_n(rst_n), .scan_mode, .scan_rst_n, .rst_n(rc)); rst_sync rs1(.clk(clk_mem), .arst_n(rst_n), .scan_mode, .scan_rst_n, .rst_n(rm));
  d1 regs(.clk_i(clk), .rst_ni(rc), .req, .we, .addr, .wdata, .be, .rdata, .err, .reg2hw(r), .hw2reg(h), .intr_o(irq));
  always_ff @(posedge clk or negedge rc) if (!rc) perf <= '0; else if (iv && ir) perf <= perf + 1;
  always_comb begin h = '0; h.intr.d = {7'b0, done} | r.intr.q; h.intr.de = done; h.perf.d = perf; end
  afifo #(.W(32), .A(3)) fin(.wclk(clk_mem), .wrst_n(rm), .winc(mv), .wdata(md), .wfull(full), .rclk(clk), .rrst_n(rc), .rinc(ir), .rdata(din), .rempty(empty), .wlevel());
  assign mrdy = ~full; assign iv = ~empty;
  cg cg_a(.clk, .en(r.ch[0].en.q | r.ch[1].en.q), .te, .gclk(g));
  a1 #(.N(4)) core(.clk(g), .rst_n(rc), .start(r.ch[0].en.q & r.ch[0].en.qe), .din, .in_valid(iv), .in_ready(ir), .shift(r.ch[1].base.q[4:0]), .len(r.ch[1].base.q[15:8]), .dout, .out_valid(ov), .done);
  logic fe; afifo #(.W(32), .A(2)) fo(.wclk(g), .wrst_n(rc), .winc(ov), .wdata(dout), .wfull(), .rclk(clk_mem), .rrst_n(rm), .rinc(rr), .rdata(res), .rempty(fe), .wlevel()); assign rv = ~fe;
  logic [31:0] bfr [16]; logic [3:0] bp; always_ff @(posedge clk_mem or negedge rm) if (!rm) bp <= '0; else if (rr & rv) bp <= bp + 1; always_ff @(posedge clk_mem) if (rr & rv) bfr[bp] <= res;
  logic [15:0] tb0; b1 fpu(.clk_i(g), .rst_ni(rc), .op({3{dout[18:0]}}), .rm(r.ch[2].base.q[2:0]), .v(ov), .neg(r.ch[2].base.q[4:3]), .r0(tb0), .r1(), .r2(), .f(), .vo()); 
  always_ff @(posedge g) tail <= tb0 ^ bfr[r.ch[3].base.q[3:0]][15:0];
endmodule
