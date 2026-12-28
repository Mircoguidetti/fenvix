// a12 quiet wide
module t(input clk, input [99:0] a, b, input [15:0] c, output reg [15:0] y); wire [99:0] w = a & b & ~a; always @(w) y = c; endmodule
