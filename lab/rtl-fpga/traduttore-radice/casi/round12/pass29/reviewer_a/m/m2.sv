module m2(input clk, input [7:0] a, output [7:0] o);
  localparam [7:0] P = 8'h35; localparam int K = P[9:4]==6'd3 ? 5 : 9; assign o=a+8'(K);
endmodule
