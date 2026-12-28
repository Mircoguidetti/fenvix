// h5 waits: standard runs once
module t(input clk, input a, input [3:0] c, output reg [3:0] n); wire w = 1'b0 & a; always @(w) n = 5; endmodule
