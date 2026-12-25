module fb5(input clk, input [63:0] a, b, input [6:0] n, output [63:0] y, z, w, output [127:0] m, output signed [63:0] d);
 assign y = a >> n; assign z = $signed(a) >>> n; assign w = {a, b} >> n; assign m = a * b; assign d = $signed(a) / $signed({b[63:32], 32'd1});
endmodule
