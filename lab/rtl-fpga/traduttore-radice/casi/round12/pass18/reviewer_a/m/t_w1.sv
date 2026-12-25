module t_w1(input clk, input [7:0] a, output [7:0] y); logic [7:0] m [6]; wire [2:0] n = 7; always_ff @(posedge clk) m[a[1:0]] <= a; assign y = m[n]; endmodule
