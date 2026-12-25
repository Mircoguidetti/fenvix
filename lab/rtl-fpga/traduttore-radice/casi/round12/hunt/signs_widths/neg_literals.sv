module neg_literals(input clk, input [7:0] a, output [15:0] o1, o2, o3, o4, output o5, o6);
  assign o1 = a + -8'd1; assign o2 = a * -1; assign o3 = -a; assign o4 = ~a;
  assign o5 = (a - 8'd1) > 8'd250; assign o6 = (a - 1) > 250;
endmodule
