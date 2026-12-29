module s #(parameter D=5)(input clk, input [3:0] e = D, output reg [3:0] q = D); always @(posedge clk) q <= q + e; endmodule
module t(input clk, output [3:0] y, z); s #(5) u(clk, 4'd5, y); s #(7) v(clk, 4'd1, z); endmodule
