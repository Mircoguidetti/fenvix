module t(input clk, input a, b, input [3:0] x, output [3:0] y); reg [3:0] n = 4'd9; always @(posedge clk) if (a) n <= x; always @(posedge clk) if (b) n[2:1] <= x[3:2]; assign y = n; endmodule
