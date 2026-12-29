module t(input clk, input [7:0] x, output logic h); always_ff @(posedge clk) h <= 16'(x*x) + 16'(x) == 16'd930; endmodule
