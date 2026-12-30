// vector unit: SIMD ALU 512 bits, element widths 8/16/32, masks, reductions, saturating, shifts, slides
package vu; typedef enum logic [3:0] {ADD, SUB, SADD, SSUBU, MIN, MAXU, SLL, SRA, AND, XOR, MERGE, SLIDE, REDSUM, CMPLT} op_e; typedef enum logic [1:0] {E8, E16, E32} sew_e;
 typedef struct packed {op_e op; sew_e sew; logic vm; logic [5:0] sl; logic [4:0] vd, va, vb;} ins_t; endpackage
module lane_alu import vu::*; #(parameter int W = 8) (input op_e op, input logic [W-1:0] a, b, input logic m, output logic [W-1:0] y, output logic f);
  logic signed [W:0] s; logic [W:0] u; localparam int SH = $clog2(W);
  always_comb begin s = $signed(a) + $signed(b); u = {1'b0, a} - {1'b0, b}; y = '0; f = 0;
    unique case (op) ADD, REDSUM: y = a + b; SUB: y = u[W-1:0]; SADD: begin f = s[W] ^ s[W-1]; y = f ? {s[W], {(W-1){!s[W]}}} : s[W-1:0]; end SSUBU: begin f = u[W]; y = u[W] ? '0 : u[W-1:0]; end
      MIN: y = $signed(a) < $signed(b) ? a : b; MAXU: y = a > b ? a : b; SLL: y = a << b[SH-1:0]; SRA: y = $signed(a) >>> b[SH-1:0]; AND: y = a & b; XOR: y = a ^ b; MERGE: y = m ? a : b; CMPLT: y = W'($signed(a) < $signed(b)); SLIDE: y = b; endcase end
endmodule
module c02 import vu::*; #(parameter int VL = 512) (input logic clk, rst_n, iv, input ins_t ins, input logic lw, input logic [4:0] la, input logic [VL-1:0] ld, output logic [VL-1:0] vo, output logic sat, output logic [31:0] red);
  logic [VL-1:0] rf [32]; logic [VL-1:0] a, b, r8, r16, r32, res; ins_t q; logic v; logic [VL/8-1:0] mk, f8, be; logic [VL/16-1:0] f16; logic [VL/32-1:0] f32;
  for (genvar i = 0; i < VL/8; i++) begin : g8 lane_alu #(8) u (.op(q.op), .a(a[8*i+:8]), .b(b[8*i+:8]), .m(mk[i]), .y(r8[8*i+:8]), .f(f8[i])); end
  for (genvar i = 0; i < VL/16; i++) begin : g16 lane_alu #(16) u (.op(q.op), .a(a[16*i+:16]), .b(b[16*i+:16]), .m(mk[i]), .y(r16[16*i+:16]), .f(f16[i])); end
  for (genvar i = 0; i < VL/32; i++) begin : g32 lane_alu #(32) u (.op(q.op), .a(a[32*i+:32]), .b(b[32*i+:32]), .m(mk[i]), .y(r32[32*i+:32]), .f(f32[i])); end
  always_comb begin for (int i = 0; i < VL/8; i++) be[i] = q.vm || mk[i >> q.sew]; unique case (q.sew) E8: res = r8; E16: res = r16; E32: res = r32; default: res = 'x; endcase
    if (q.op == SLIDE) res = (a >> {q.sl, 3'b0}) | (b << (VL - {q.sl, 3'b0}));
    red = '0; for (int i = 0; i < VL/32; i++) red += res[i*32+:32]; end
  assign mk = rf[0][VL/8-1:0]; assign vo = rf[q.vd];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v <= 0; q <= '0; sat <= 0; a <= '0; b <= '0; end else begin v <= iv; if (iv) begin q <= ins; a <= rf[ins.va]; b <= rf[ins.vb]; end
    if (v) sat <= sat | (q.sew == E8 ? |f8 : q.sew == E16 ? |f16 : |f32); end
  always_ff @(posedge clk) begin if (lw) rf[la] <= ld; if (v && q.op != REDSUM) for (int i = 0; i < VL/8; i++) if (be[i]) rf[q.vd][8*i+:8] <= res[8*i+:8]; end
endmodule
