module t(input clk, input [3:0] x, output [3:0] y, z); reg [3:0] a, b; wire c3 = clk; wire n = ~clk; always @(negedge c3) a <= x; always @(negedge n) b <= a; assign y=a, z=b; endmodule
