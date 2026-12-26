// case_x_ovr
module c #(parameter logic [31:0] P = 0)(output [31:0] g); assign g = P; endmodule
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); return x == 4'b1x00 ? 1 : 2; endfunction c #(.P(f(8))) u(g); endmodule
