module A2h_latch(input clk, input [3:0] a, input [3:0] b, input [1:0] s, output reg q, output [3:0] z);
  reg [3:0] t; assign z = t;
  always_latch if (s[1]) t[3] = b[2];
  always @* begin t[2:0] = a[2:0]; q = ^t; t[2:0] = b[2:0]; end
endmodule
