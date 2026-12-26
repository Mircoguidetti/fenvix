module s(input clk, input rst, input [7:0] d, output reg [7:0] q); wire r = rst & 1'b1; always @(posedge clk or posedge r) if (r) q <= 0; else q <= d; endmodule
module t(input clk, input [7:0] d, input rst, output [7:0] y, z); s a(clk, 1'b0, d, y); s b(clk, rst, d, z); endmodule
