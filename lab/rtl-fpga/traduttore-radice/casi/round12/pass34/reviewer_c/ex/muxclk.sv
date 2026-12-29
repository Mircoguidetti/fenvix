module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg s; always @(negedge clk) s <= en; wire g = s ? clk : ~clk; always @(posedge g) q <= q + 1; assign w=s;
endmodule
