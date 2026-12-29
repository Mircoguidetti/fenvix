module t(input clk, input [15:0] x, y, output logic h); always_ff @(posedge clk) h <= 32'(x*x) + 32'(y*y) == 32'd25000000; endmodule
