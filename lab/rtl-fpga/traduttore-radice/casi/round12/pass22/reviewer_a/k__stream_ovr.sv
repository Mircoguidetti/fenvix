// stream_ovr
module c #(parameter logic [31:0] P = 0)(output [31:0] g); assign g = P; endmodule
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic [7:0] b; logic [15:0] r; b = x; r = 16'({<<{b}}); return r; endfunction c #(.P(f(1))) u(g); endmodule
