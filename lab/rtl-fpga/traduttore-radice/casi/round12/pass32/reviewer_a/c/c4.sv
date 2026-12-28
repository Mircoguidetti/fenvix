// c4 child depends on an input
module s(input [7:0] a, output [7:0] q); assign q = a + 1; endmodule
module t(input clk, input [7:0] a, output [7:0] y, output reg [7:0] r); logic [7:0] m [0:1] = '{8'd1, 8'd2}; s u(a, m[0]); initial r = m[0]; assign y = m[1]; endmodule
