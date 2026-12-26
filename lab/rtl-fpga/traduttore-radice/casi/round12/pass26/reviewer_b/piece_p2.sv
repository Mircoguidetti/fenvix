module p2(input [7:0] a, output [15:0] z); localparam logic signed [1:0][3:0] K = 8'h93; assign z = K[1:0]; endmodule
