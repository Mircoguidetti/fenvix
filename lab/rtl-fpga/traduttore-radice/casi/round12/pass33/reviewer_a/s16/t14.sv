module t(input clk, input [7:0] a, output reg [7:0] y, output [7:0] w); reg [7:0] k; initial begin k = 8'h5A; k = k + 1; end assign w = k; always @(k or a) y = a ^ k; endmodule
