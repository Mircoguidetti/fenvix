module t_0f(input clk, input [7:0] a, output [15:0] o); localparam [7:0] n = 0, m = 5; assign o = (m % n) == (n << m) ? 1 : 2; endmodule
