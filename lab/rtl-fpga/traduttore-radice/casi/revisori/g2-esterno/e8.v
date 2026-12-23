module t(input clk, input a, input [3:0] x, output [3:0] y); reg [3:0] n; initial n <= 4'd9; always @(posedge clk) if (a) n <= x;  assign y = n; endmodule
