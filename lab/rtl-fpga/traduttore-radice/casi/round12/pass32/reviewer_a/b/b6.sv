// b6 same, only the rest read by an initial
module s4(input [3:0] a, output [3:0] q); assign q = a; endmodule
module t(input clk, input [7:0] a, output [7:0] y, output reg [3:0] r); logic [7:0] w = 8'h39; s4 v(a[7:4], w[7:4]); initial r = w[3:0]; assign y = w; endmodule
