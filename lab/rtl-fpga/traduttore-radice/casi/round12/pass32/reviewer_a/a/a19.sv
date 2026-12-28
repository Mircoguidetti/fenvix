// a19 star with constant
module t(input clk, input a, input [15:0] c, output reg [15:0] y); wire w = a | !a; always @* y = w ? 16'd5 : 16'd6; endmodule
