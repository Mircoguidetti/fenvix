module p4(input [15:0] a, output [15:0] y);
 localparam logic [3:0] X = 4'b1x00; localparam int W = X > 3 ? 5 : 6; assign y = W;
endmodule
