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
