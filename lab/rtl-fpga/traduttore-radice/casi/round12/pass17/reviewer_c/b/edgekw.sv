module t(input clk, input [3:0] d, output logic [3:0] y); always @(edge clk) y <= d; endmodule
