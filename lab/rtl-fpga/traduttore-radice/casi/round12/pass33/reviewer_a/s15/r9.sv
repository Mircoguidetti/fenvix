module t(input clk, input [3:0] a, output logic [3:0] y, z); always @(edge clk) y <= y + a; always @(clk) z <= y; endmodule
