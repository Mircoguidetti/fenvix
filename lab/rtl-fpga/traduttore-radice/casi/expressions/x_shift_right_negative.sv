module x_shift_right_negative(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam signed [7:0] K = -8'sd3; localparam R = 16'd40 >> K; always @(posedge clk) q <= d % (16'h346e >> K) + R;
endmodule
