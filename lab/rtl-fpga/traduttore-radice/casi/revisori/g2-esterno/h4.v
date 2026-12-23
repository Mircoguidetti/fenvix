module t(input clk, input rst_n, input [3:0] x, output [3:0] y); reg [3:0] n; always @(posedge clk or posedge (rst_n == 1'b0)) if (rst_n == 0) n <= 4'd9; else n <= x;  assign y = n; endmodule
