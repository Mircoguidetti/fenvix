module t(input clk, input rst_n, input [3:0] x, output [3:0] y); reg [3:0] n; always @(posedge (~clk)) n <= x;  assign y = n; endmodule
