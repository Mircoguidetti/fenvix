module p3(input [15:0] a, output [15:0] y);
 localparam int K [3] = '{1, 2, 3}; localparam int Q = K[3] + 1; assign y = Q;
endmodule
