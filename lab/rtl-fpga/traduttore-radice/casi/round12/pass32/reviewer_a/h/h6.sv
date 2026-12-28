// h6 waits by public
module t(input clk, input a, input [3:0] c, output reg [3:0] n, output reg [3:0] m); wire w = a & !a; initial m = 1; always @(w) begin n = 5; m <= c; end endmodule
