module t(input clk, input [31:0] rs1, imm, input [31:0] d, output logic [31:0] q); wire [31:0] ad = rs1 + imm; always_ff @(posedge clk) if (ad[31:12] == 20'h10013) q <= d; endmodule
