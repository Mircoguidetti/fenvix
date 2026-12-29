module t(input clk, input [15:0] a, b, c, d, input [31:0] f, h, output logic q);  wire [19:0] s = 4'd10 * a + b; always_ff @(posedge clk) q <= s >= 20'd600001; endmodule
