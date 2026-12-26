// cast_ovr
module c #(parameter logic [31:0] P = 0)(output [31:0] g); assign g = P; endmodule
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic [3:0][7:0] v; v = x; return 8'(v >> 4); endfunction c #(.P(f(32'h12345678))) u(g); endmodule
