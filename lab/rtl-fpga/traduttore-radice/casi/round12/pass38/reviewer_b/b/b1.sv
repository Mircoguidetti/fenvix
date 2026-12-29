module b1(input clk, input [3:0] a, output real r, output logic [3:0] q);
 always_ff @(posedge clk) q <= a; assign r = a * 0.5;
endmodule
