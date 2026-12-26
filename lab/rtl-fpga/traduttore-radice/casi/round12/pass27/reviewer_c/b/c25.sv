module top(input clk, input clk2, input [3:0] a, output o1, output o2, output logic q);
 assign o1 = clk2; assign o2 = clk & a[0]; always_ff @(posedge clk) q <= o1;
endmodule
