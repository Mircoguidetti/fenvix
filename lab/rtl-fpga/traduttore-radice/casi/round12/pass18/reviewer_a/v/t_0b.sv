module t_0b(input clk, input [7:0] a, output [15:0] o); localparam [15:0] D = 0, N = 100; assign o = N / D + 3; endmodule
