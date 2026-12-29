module t(input clk, input [3:0] a, output logic [3:0] y); always @(posedge clk) y <= a ^ {4{clk}}; endmodule
