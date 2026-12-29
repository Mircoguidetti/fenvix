module t(input clk, input [15:0] a, b, c, d, input [31:0] f, h, output logic q);  wire [15:0] s = a + b; always_ff @(posedge clk) q <= a > b && s > 16'd60001; endmodule
