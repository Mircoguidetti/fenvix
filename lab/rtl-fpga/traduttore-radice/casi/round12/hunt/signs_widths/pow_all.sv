module pow_all(input clk, input signed [7:0] a, input signed [3:0] b, input [7:0] c, input [3:0] e, output [15:0] o1, o2, o3, o4, output [31:0] o5, output [39:0] o6, output [79:0] o7);
  assign o1 = a ** b; assign o2 = c ** e; assign o3 = a ** e; assign o4 = c ** b;
  assign o5 = 2 ** e; assign o6 = (-3) ** e; assign o7 = 80'(c) ** e;
endmodule
