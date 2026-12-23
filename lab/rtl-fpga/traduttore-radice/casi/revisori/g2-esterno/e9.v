module t(input clk, input a, input [3:0] x, output [3:0] y); reg [3:0] n = 4'd1; initial begin n = 4'd9; #5 n = 4'd2; end always @(posedge clk) if (a) n <= x;  assign y = n; endmodule
