module t(input clk, input [15:0] a, b, c, d, e, input signed [15:0] x, z, w, input [7:0] k, output logic q);  wire signed [31:0] m = x * z; always_ff @(posedge clk) q <= m < -32'sd100000; endmodule
