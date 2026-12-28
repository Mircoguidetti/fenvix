// h3 task of an initial, ordinary
module t(input clk, input rst, input a, b, input [3:0] c, output reg [3:0] n); task clear; n = 0; endtask wire w = a ^ b; initial clear; always @(w or rst) if (rst) clear; else n = c; endmodule
