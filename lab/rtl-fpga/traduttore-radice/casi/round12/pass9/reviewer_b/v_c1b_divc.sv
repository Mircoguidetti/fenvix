module t(input clk, input signed [3:0] i, output signed [31:0] q, output signed [7:0] p, output reg signed [31:0] r);
  wire signed [31:0] a = 32'sh80000000, b = -1; assign q = (a / b) ^ i;
  reg signed [31:0] c, d; always @(posedge clk) begin c <= 32'h80000000; d <= -1; r <= (c / d) ^ i; end
  wire signed [7:0] e = -128, f = -1; assign p = (e / f) + i;
endmodule
