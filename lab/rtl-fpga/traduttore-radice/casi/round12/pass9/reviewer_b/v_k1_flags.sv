// carry flag of a 64-bit ALU
module t(input clk, input [63:0] a, b, input [1:0] op, input cin, output logic [63:0] y, output logic cf, zf, bcs, output logic [7:0] ie);
  logic [64:0] s;
  always_comb begin
    case (op) 2'd0: s = {1'b0, a} + {1'b0, b}; 2'd1: s = {1'b0, a} - {1'b0, b}; 2'd2: s = {1'b0, a} + {1'b0, b} + 65'(cin); default: s = {1'b0, a & b}; endcase
    y = s[63:0]; zf = y == 0; cf = s[64] ^ (op == 2'd1);
    if (cf) ie = 8'h80; else ie = 8'h01; bcs = cf && !zf;
  end
endmodule
