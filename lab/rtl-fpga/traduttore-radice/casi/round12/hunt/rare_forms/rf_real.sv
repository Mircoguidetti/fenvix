module rf_real(input clk, input [7:0] a, output [7:0] q); localparam real R = 2.5; localparam int K = R * 3; assign q = a + K; endmodule
