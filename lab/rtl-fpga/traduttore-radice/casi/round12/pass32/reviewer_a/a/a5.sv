// a5 quiet array nonblocking
module t(input clk, input a, input [1:0] i, input [3:0] c, output [3:0] y); reg [3:0] m [0:3]; wire w = a & !a; always @(w) m[i] <= c; assign y = m[i]; endmodule
