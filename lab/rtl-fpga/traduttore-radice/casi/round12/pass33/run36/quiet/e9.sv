module s(input a, b, z, output reg [3:0] y, input clk); wire w = a & b; always @(w or posedge z) y = 4'd5 + {3'd0, w}; endmodule
module t(input clk, a, b, output [3:0] y1, y2, y3); wire n = 0;
 s u1(a, ~a, n, y1, clk); s u2(a, b, n, y2, clk); s u3(1'b1, 1'b1, n, y3, clk); endmodule
