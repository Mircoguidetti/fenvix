module cu4(input clk, input [3:0] a, output reg [3:0] y); reg [3:0] r; initial r = 5; wire [3:0] w = r + 1; wire c0 = w == 0; always @(c0) y = r; endmodule
