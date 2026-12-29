module t(input clk, input [15:0] x, output logic h); always_ff @(posedge clk) h <= 32'(x*x) == 32'd1522756; endmodule
