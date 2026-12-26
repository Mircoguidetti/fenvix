// sum_ovr
module c #(parameter logic [31:0] P = 0)(output [31:0] g); assign g = P; endmodule
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic [3:0] m [2]; m[0] = x; m[1] = x; return m.sum(); endfunction c #(.P(f(9))) u(g); endmodule
