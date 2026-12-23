module t(input clk, input rst, input a, input [3:0] x, output [3:0] y); reg [3:0] n = 4'd3; always @(posedge clk or posedge rst) if (rst) n <= 4'd9; else if (a) n <= x;  assign y = n; endmodule
