module t(input clk, input [15:0] a, b, c, d, input [31:0] f, h, output logic q);  wire [16:0] s = a + b; always_ff @(posedge clk) q <= s > 17'd100001; endmodule
