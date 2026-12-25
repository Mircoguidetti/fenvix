module t(input clk, input signed [64:0] a, b, input signed [32:0] c, d, input signed [128:0] e, f, output signed [64:0] x, output signed [32:0] y, output signed [128:0] z);
  assign x = (a + b) >>> 130; assign y = (c + d) >>> 64; assign z = (e + f) >>> 200;
endmodule
