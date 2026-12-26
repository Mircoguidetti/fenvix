module t(input clk, input [3:0] a, output reg [3:0] y); reg [3:0] t; always @* begin y=t; t=a; end endmodule
