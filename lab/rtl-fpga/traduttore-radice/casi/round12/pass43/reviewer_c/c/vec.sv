// vector unit: lanes, ops, masked writes, reduction tree, 1024-bit registers
`define FF(q,d,clk,rst_n,rv) always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= rv; else q <= d;
package vpkg;
 typedef enum logic [3:0] {VADD=0, VSUB, VMUL, VMAC, VMAX, VMIN, VSHL, VSRA, VRED, VSEL, VCLIP, VABS} vop_e;
 typedef enum logic [1:0] {E8, E16, E32} sew_e;
endpackage
module vlane import vpkg::*; #(parameter LW = 64) (input vop_e op, input sew_e sew, input logic [LW-1:0] a, b, c, input logic [LW/8-1:0] m, output logic [LW-1:0] y);
  logic [2:0][LW-1:0] r;
  for (genvar s = 0; s < 3; s++) begin : g_s
    localparam int EW = 8 << s; localparam int NE = LW / EW;
    for (genvar e = 0; e < NE; e++) begin : g_e
      wire signed [EW-1:0] x = a[e*EW +: EW], z = b[e*EW +: EW], w = c[e*EW +: EW];
      logic signed [2*EW-1:0] mu; logic signed [EW:0] sa; logic [EW-1:0] o;
      assign mu = x * z;
      assign sa = (op == VSUB) ? x - z : x + z;
      always_comb begin
        unique case (op)
          VADD, VSUB: o = sa[EW-1:0];
          VMUL: o = mu[EW-1:0];
          VMAC: o = mu[EW-1:0] + w;
          VMAX: o = x > z ? x : z;
          VMIN: o = x < z ? x : z;
          VSHL: o = x << z[s+2:0];
          VSRA: o = x >>> z[$clog2(EW)-1:0];
          VCLIP: o = sa > $signed({2'b00, {(EW-1){1'b1}}}) ? {1'b0, {EW-1{1'b1}}} : sa < -(2**(EW-1)) ? {1'b1, {EW-1{1'b0}}} : sa[EW-1:0];
          VABS: o = x[EW-1] ? -x : x;
          VSEL: o = m[e*EW/8] ? x : z;
          default: o = '0;
        endcase
      end
      assign r[s][e*EW +: EW] = (m[e*EW/8] || op == VSEL) ? o : w;
    end
  end
  assign y = r[sew];
endmodule
module vunit import vpkg::*; #(parameter VL = 1024, NR = 16, LW = 64) (input logic clk, rst_n, v_i, input logic [3:0] op_i, input logic [1:0] sew_i,
  input logic [$clog2(NR)-1:0] vs1, vs2, vd, input logic vm, input logic ld_v, input logic [$clog2(NR)-1:0] ld_d, input logic [VL-1:0] ld_data, input logic [VL/8-1:0] ld_be,
  output logic [VL-1:0] st_o, output logic signed [31:0] red_o);
  logic [VL-1:0] vrf [NR]; logic [VL-1:0] a_q, b_q, c_q, y, y_q; logic [VL/8-1:0] m_q; vop_e op_q; sew_e sew_q; logic v_q, v2_q; logic [$clog2(NR)-1:0] d_q, d2_q;
  always_ff @(posedge clk) begin
    if (v_i) begin a_q <= vrf[vs1]; b_q <= vrf[vs2]; c_q <= vrf[vd]; m_q <= vm ? {VL/8{1'b1}} : vrf[0][VL/8-1:0]; op_q <= vop_e'(op_i); sew_q <= sew_e'(sew_i == 3 ? 0 : sew_i); d_q <= vd; end
    if (v2_q) vrf[d2_q] <= y_q;
    if (ld_v) for (int i = 0; i < VL/8; i++) if (ld_be[i]) vrf[ld_d][i*8 +: 8] <= ld_data[i*8 +: 8];
    y_q <= y; d2_q <= d_q;
  end
  `FF(v_q, v_i, clk, rst_n, 1'b0) `FF(v2_q, v_q && op_q != VRED, clk, rst_n, 1'b0)
  vlane #(LW) u_l [VL/LW-1:0] (.op(op_q), .sew(sew_q), .a(a_q), .b(b_q), .c(c_q), .m(m_q), .y(y));
  // reduction tree of 32-bit
  localparam NL = VL/32; logic signed [31:0] t [2*NL-1];
  for (genvar i = 0; i < NL; i++) assign t[NL-1+i] = $signed(a_q[i*32 +: 32]);
  for (genvar i = 0; i < NL-1; i++) assign t[i] = t[2*i+1] + t[2*i+2];
  always_ff @(posedge clk) if (v_q && op_q == VRED) red_o <= t[0];
  assign st_o = vrf[vs1];
endmodule
