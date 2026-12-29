module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [3:0] m [0:3]; always @* if (en) m[a[1:0]] = b; assign w = m[a[3:2]]; always @(posedge clk) q <= w;
endmodule
