module sub2; reg [7:0] r; wire [7:0] x = r + 3; endmodule
module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [7:0] z; sub2 u(); always @(posedge clk) u.r <= a; always @(posedge clk) q <= u.r; assign w=u.x;
endmodule
