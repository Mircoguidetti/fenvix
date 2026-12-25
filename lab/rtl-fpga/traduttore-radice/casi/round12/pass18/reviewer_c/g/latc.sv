module t(input clk, input en, r, input [3:0] a, output reg [3:0] x, y); always @* if (r) x = 0; else if (en) x = a; always @(posedge clk) y <= x; endmodule
