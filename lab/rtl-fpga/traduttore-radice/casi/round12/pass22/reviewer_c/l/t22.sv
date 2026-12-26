module t22(input clk, input [7:0] a, output logic [7:0] y); always @(negedge clk) y <= a; endmodule
