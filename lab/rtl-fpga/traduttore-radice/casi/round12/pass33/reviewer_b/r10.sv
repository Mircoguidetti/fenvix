module t(input clk, input [15:0] a, b, c, d, input [31:0] f, h, output logic q);  wire [32:0] s = f + h; always_ff @(posedge clk) q <= s[32:16] > 17'd100001; endmodule
