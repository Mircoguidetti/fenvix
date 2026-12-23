module t(input clk, input rst_n, input [3:0] x, output [3:0] y); reg [3:0] n; wire r = rst_n ? 1'b0 : 1'b1; always @(posedge clk or posedge r) if (r) n <= 4'd9; else n <= x;  assign y = n; endmodule
