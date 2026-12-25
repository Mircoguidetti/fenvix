module cu5(input clk, input [3:0] a, output reg [3:0] y); wire c0 = 0; wire c1 = ~c0; always @(c1) y = a; endmodule
