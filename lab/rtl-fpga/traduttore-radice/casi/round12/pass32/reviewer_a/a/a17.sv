// a17 quiet and starts another
module t(input clk, input a, input [15:0] c, output reg [15:0] y, output reg [3:0] n); wire w = a & !a; always @(w) y = 5; always @(y) n = n + 1; endmodule
