module t(input clk, input [3:0] x, output [3:0] y, z, v, w); reg [3:0] a, b, c, d; wire n1 = ~clk; wire c2 = ~n1; wire c3 = clk;
 always @(posedge clk) a <= x; always @(posedge c2) b <= a; always @(posedge c3) c <= b; always @(posedge clk) d <= c; assign y=a, z=b, v=c, w=d; endmodule
