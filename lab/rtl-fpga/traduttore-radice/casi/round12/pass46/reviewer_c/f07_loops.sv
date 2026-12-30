// hardware loops, instruction decode with casez, vector length, small register file, forwarding, enum names; nested functions
package isa; typedef enum logic [6:0] {OPV = 7'b1010111, LD = 7'b0000111, ST = 7'b0100111, ALU = 7'b0110011, IMM = 7'b0010011, BR = 7'b1100011} opc_e;
  typedef struct packed { logic [6:0] f7; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] rd; opc_e op; } r_t;
  typedef union packed { r_t r; logic [31:0] w; } ins_t;
  typedef struct packed { logic wen, imm, br, vec, ill; logic [3:0] alu; logic [31:0] im; } dec_t;
  function automatic dec_t dec(ins_t i); dec = '0; casez ({i.r.f7, i.r.f3, i.r.op})
    {7'b0?00000, 3'b000, ALU}: begin dec.wen = 1; dec.alu = i.w[30] ? 4'd1 : 4'd0; end
    {7'b0000000, 3'b???, ALU}: begin dec.wen = 1; dec.alu = {1'b0, i.r.f3} | 4'd8; end
    {7'b???????, 3'b???, IMM}: begin dec.wen = 1; dec.imm = 1; dec.im = {{20{i.w[31]}}, i.w[31:20]}; dec.alu = i.r.f3 == 0 ? 4'd0 : {1'b1, i.r.f3}; end
    {7'b???????, 3'b0??, BR}: begin dec.br = 1; dec.im = {{19{i.w[31]}}, i.w[31], i.w[7], i.w[30:25], i.w[11:8], 1'b0}; end
    {7'b?????1?, 3'b0?0, OPV}, {7'b?????1?, 3'b10?, OPV}: dec.vec = 1; default: dec.ill = 1; endcase endfunction
  function automatic logic [31:0] alu(logic [3:0] o, logic signed [31:0] a, b); case (o) 0: return a + b; 1: return a - b; 4'd8: return a + b; 4'd9: return a << b[4:0]; 4'd10: return 32'(a < b); 4'd11: return 32'($unsigned(a) < $unsigned(b)); 4'd12: return a ^ b; 4'd13: return a >>> b[4:0]; 4'd14: return a | b; default: return a & b; endcase endfunction
endpackage
module f07 import isa::*; (input logic clk, rst_n, iv, input ins_t i, output logic [31:0] pc, wb, output dec_t d_o, output logic flush, input logic [1:0][31:0] ls, le, input logic [1:0][15:0] lc, input logic lset);
  logic [31:0] rf [32]; dec_t d, dx; logic [31:0] a, b, x, y, pcx; logic [4:0] rdx; logic vx; logic [2:0] f3x; logic [1:0][15:0] cnt; logic tk;
  assign d = dec(i); assign d_o = d;
  assign a = i.r.rs1 == 0 ? '0 : vx && dx.wen && rdx == i.r.rs1 ? wb : rf[i.r.rs1]; assign b = d.imm ? d.im : i.r.rs2 == 0 ? '0 : vx && dx.wen && rdx == i.r.rs2 ? wb : rf[i.r.rs2];
  assign wb = alu(dx.alu, x, y), tk = vx & dx.br & ((x == y) ^ f3x[0]), flush = tk;
  always_ff @(posedge clk) if (vx && dx.wen && rdx != 0) rf[rdx] <= wb;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin vx <= 0; pc <= 32'h80; dx <= '0; rdx <= 0; x <= 0; y <= 0; f3x <= 0; pcx <= 0; cnt <= '0; end
    else begin vx <= iv & ~tk; if (iv) begin dx <= d; rdx <= i.r.rd; x <= a; y <= b; f3x <= i.r.f3; pcx <= pc; end
      if (lset) cnt <= lc; 
      if (tk) pc <= pcx + dx.im; else if (iv) begin pc <= pc + 4; for (int k = 1; k >= 0; k--) if (cnt[k] != 0 && pc == le[k]) begin pc <= ls[k]; cnt[k] <= cnt[k] - 1'b1; end end end
endmodule
