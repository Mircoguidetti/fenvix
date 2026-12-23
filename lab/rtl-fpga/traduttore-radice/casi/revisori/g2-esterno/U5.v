module t(input clk, input a, b, input [3:0] x, output [3:0] y); reg [3:0] n = 4'd9; always @(posedge clk) n[1:0] <= x[1:0]; assign y = n; initial n[3:2] = 2'd1; endmodule
