module t(input clk, input rst, input rst_n, input [3:0] x, output [3:0] y, z, w); reg [3:0] a, b, c; wire r = ~rst_n; wire q = ~r;
 always @(posedge clk or negedge q) if (!q) a <= 6; else a <= x; always @(posedge clk or posedge r) if (!q) b <= 7; else b <= a; 
 wire k = ~rst; always @(posedge clk or negedge k) if (rst) c <= 8; else c <= b; assign y=a, z=b, w=c; endmodule
