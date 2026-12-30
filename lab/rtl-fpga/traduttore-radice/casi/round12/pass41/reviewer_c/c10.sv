// fp8 E4M3/E5M2 to bf16, mixed table, lane array through unpacked ports, vector unit with opcodes & mask, saturating ops
package vu; typedef enum logic [3:0] {ADD, SUB, MUL, MIN, MAX, SHL, SRA, ABS, MRG, SLIDE, REDSUM, CVT43, CVT52} op_t; typedef struct packed {op_t op; logic sat, sew16, vm; logic [4:0] sh;} uop_t; endpackage
module lane import vu::*; #(parameter int ID = 0, parameter int NL = 4) (input logic clk, input uop_t u, input logic v, input logic [31:0] a, b, m_in [NL], input logic [3:0] mk, output logic [31:0] r);
  logic [31:0] n;
  function automatic logic [15:0] cvt43(input logic [7:0] f); logic [2:0] mm; logic [7:0] ee; mm = f[2:0]; ee = {4'b0, f[6:3]};
    if (f[6:0] == 7'h7f) return {f[7], 8'hff, 7'h40}; if (ee == 0) begin if (mm == 0) return {f[7], 15'b0}; ee = 121; for (int z = 0; z < 3; z++) if (!mm[2]) begin mm <<= 1; ee--; end return {f[7], ee - 8'd0, mm[1:0], 5'b0}; end return {f[7], ee + 8'd120, mm, 4'b0}; endfunction
  function automatic logic [15:0] cvt52(input logic [7:0] f); casez (f[6:0]) 7'b11111_00: return {f[7], 8'hff, 7'h0}; 7'b11111_??: return {f[7], 8'hff, 7'h40}; 7'b0: return {f[7], 15'h0}; 7'b00000_1?: return {f[7], 8'd112, f[0], 6'b0}; 7'b00000_01: return {f[7], 8'd111, 7'b0}; default: return {f[7], 8'(f[6:2]) + 8'd112, f[1:0], 5'b0}; endcase endfunction
  always_comb begin n = r;
    if (u.sew16) for (int i = 0; i < 2; i++) begin automatic logic signed [15:0] x = a[16*i +: 16], y = b[16*i +: 16]; automatic logic signed [16:0] t = 0;
      case (u.op) ADD: t = x + y; SUB: t = x - y; MIN: t = x < y ? x : y; MAX: t = x > y ? x : y; SHL: t = x << u.sh; SRA: t = x >>> u.sh[3:0]; ABS: t = x[15] ? -x : x; MUL: t = 17'((32'(x) * y) >>> 15);
        CVT43: t = cvt43(a[8*i +: 8]); CVT52: t = cvt52(a[8*i +: 8]); default: t = y; endcase
      if (u.sat && t[16] != t[15]) t = t[16] ? -17'sd32768 : 17'sd32767;
      if (u.vm || mk[2*i]) n[16*i +: 16] = t[15:0]; end
    else for (int i = 0; i < 4; i++) begin automatic logic signed [7:0] x = a[8*i +: 8], y = b[8*i +: 8]; automatic logic signed [8:0] t;
      unique0 case (u.op) inside ADD: t = x + y; SUB: t = x - y; [MIN:MAX]: t = (x < y) ^ (u.op == MAX) ? x : y; SHL: t = x << u.sh[2:0]; SRA: t = x >>> u.sh; default: t = {y[7], y}; endcase
      if (u.sat) t = t > 127 ? 127 : t < -128 ? -128 : t;
      if (u.vm | mk[i]) n[8*i +: 8] = t; end
    if (u.op == SLIDE) n = m_in[(ID + u.sh) % NL]; if (u.op == REDSUM) begin n = 0; foreach (m_in[i]) n += m_in[i]; end
  end
  always_ff @(posedge clk) if (v) r <= n;
endmodule
module c10 import vu::*; #(parameter NL = 4) (input logic clk, input logic v, input uop_t u, input logic [31:0] a [NL], b [NL], input logic [NL*4-1:0] mk, output logic [31:0] r [NL]);
  lane #(.NL(NL)) u0 (.clk, .u, .v, .a(a[0]), .b(b[0]), .m_in(r), .mk(mk[3:0]), .r(r[0]));
  for (genvar i = 1; i < NL; i++) lane #(.ID(i), .NL(NL)) l (.clk, .u, .v, .a(a[i]), .b(b[i]), .m_in(r), .mk(mk[4*i +: 4]), .r(r[i]));
endmodule
