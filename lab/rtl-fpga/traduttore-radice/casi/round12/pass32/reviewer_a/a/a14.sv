// a14 quiet, two signals, one real
module t(input clk, input a, input [15:0] c, output reg [15:0] y); wire w = a & !a; always @(w or a) y = c; endmodule
