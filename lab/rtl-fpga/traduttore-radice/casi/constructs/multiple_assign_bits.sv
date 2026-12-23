module multiple_assign_bits(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [3:0] w; assign w[1:0] = c[3:2]; assign w[3:2] = c[1:0]; always @(posedge clk) q <= w;
endmodule

