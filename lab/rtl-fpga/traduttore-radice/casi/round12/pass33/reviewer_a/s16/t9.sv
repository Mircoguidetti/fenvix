module s(input clk, input en, input [3:0] e = 4'd9, output reg [3:0] q); always @* if (en) q = e; endmodule
module t(input clk, input en, output [3:0] y); s u(clk, en, 4'd2, y); endmodule
