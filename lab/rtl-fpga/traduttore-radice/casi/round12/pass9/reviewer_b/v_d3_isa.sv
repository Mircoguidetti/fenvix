// the overflow of the DIV instruction of RISC-V
module divu(input signed [31:0] rs1, rs2, output [31:0] rd); assign rd = rs2 == 0 ? '1 : rs1 / rs2; endmodule
module t(input clk, input [31:0] x, output logic [31:0] r, output ok);
  localparam logic signed [31:0] M = 32'h8000_0000, N = -32'sd1; wire [31:0] d; divu u(.rs1(M), .rs2(N), .rd(d)); assign ok = d == M;
  always_ff @(posedge clk) r <= x ^ d;
endmodule
