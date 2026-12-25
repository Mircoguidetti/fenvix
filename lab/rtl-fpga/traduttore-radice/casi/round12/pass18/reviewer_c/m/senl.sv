module t(input clk, input [3:0] a, b, input s, output reg [3:0] y, z); always @(a, b, s) if (s) y = a; else y = b; always @(posedge s or a) z = a; endmodule
