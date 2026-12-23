module t(input clk, input a, input [3:0] x, output [3:0] y); parameter P = 1; reg [3:0] n; initial if (P) n = 4'd9; else n = 4'd2; always @(posedge clk) if (a) n <= x;  assign y = n; endmodule
