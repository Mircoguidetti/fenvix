module t(input clk, input a, input [3:0] x, output [3:0] z); reg [3:0] y, m; always @* if (a) y = x; always @(posedge clk) m <= y; assign z = m; endmodule
