// a9 quiet with bits
module t(input clk, input a, input [1:0] i, input [3:0] c, output reg [3:0] y); wire w = a & !a; always @(w) begin y[0] = c[0]; y[1] = c[1]; y[2] = c[2]; y[3] = c[3]; end endmodule
