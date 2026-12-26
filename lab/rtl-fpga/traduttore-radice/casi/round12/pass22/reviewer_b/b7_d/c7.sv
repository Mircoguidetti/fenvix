module t(input clk, input [3:0] a, input en, output reg [3:0] y,z); always @* if (en) y=a; always_latch if (!en) z<=y; endmodule
