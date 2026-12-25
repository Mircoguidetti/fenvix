module t_w9(input clk, input [7:0] a, output [7:0] y); logic [7:0] m [6][3]; wire [2:0] n = 6; always_ff @(posedge clk) m[a[1:0]][a[3:2] % 3] <= a; assign y = m[n][1] ^ m[1][3]; endmodule
