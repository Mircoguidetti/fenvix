// inside_ovr
module c #(parameter logic [31:0] P = 0)(output [31:0] g); assign g = P; endmodule
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic signed [3:0] s; s = x; return s inside {4'd15, 4'd2}; endfunction c #(.P(f(15))) u(g); endmodule
