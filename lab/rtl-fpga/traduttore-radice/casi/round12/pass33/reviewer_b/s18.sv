module t(input clk, input [15:0] a, b, c, d, e, input signed [15:0] x, z, w, input [7:0] k, output logic q);   always_ff @(posedge clk) q <= 20'(a) + b * 20'd4 == c - 20'(d) * 8; endmodule
