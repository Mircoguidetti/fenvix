// l12 array driven in part, register in part
module s(input [3:0] a, output [3:0] q); assign q = ~a; endmodule
module t(input clk, input [3:0] a, input [1:0] i, output [3:0] y); logic [3:0] m [0:3] = '{4'd1, 4'd2, 4'd3, 4'd4}; s u(a, m[0]); s v(a + 4'd1, m[1]); assign y = m[i]; endmodule
