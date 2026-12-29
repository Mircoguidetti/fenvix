module t(input clk, input [15:0] a, b, c, d, e, input signed [15:0] x, z, w, input [7:0] k, output logic q);  wire [23:0] v = 24'(a) * a; always_ff @(posedge clk) q <= v > 24'(b) * 16; endmodule
