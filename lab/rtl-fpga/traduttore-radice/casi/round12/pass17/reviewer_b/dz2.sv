module dz2(input clk, input [7:0] a, output [7:0] y, output [7:0] m, output [7:0] z, output [7:0] k, output [7:0] v);
  wire [7:0] d; assign d = 8'd0; wire [7:0] n; assign n = 8'd200;
  assign y = a / d + 8'd5;
  assign m = (a % d) ^ 8'h0f;
  assign z = n / d + 8'd5;
  assign k = ~(a / 8'd0);
  assign v = (n % d) | 8'h30;
endmodule
