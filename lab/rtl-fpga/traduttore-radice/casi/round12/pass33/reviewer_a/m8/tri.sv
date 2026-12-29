module t(input clk, input [15:0] x, output logic h); always_ff @(posedge clk) h <= x + (x >> 1) == 16'd1500; endmodule
