// a8 quiet with a concat
module t(input clk, input a, input [1:0] i, input [3:0] c, output reg [3:0] y, z); wire w = a & !a; always @(w) {y, z} = {c, 2'b0, i}; endmodule
