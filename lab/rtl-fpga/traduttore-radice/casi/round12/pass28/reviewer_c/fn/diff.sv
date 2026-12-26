module w #(parameter logic [15:0] P = 7)(output [15:0] q); assign q = P; endmodule
module m1(output [15:0] y); function automatic logic [3:0] F(input logic [3:0] x); return x + 1; endfunction w #(.P(~F(2))) u(y); endmodule
module m2(output [15:0] y); function automatic logic [7:0] F(input logic [3:0] x); return x + 1; endfunction w #(.P(~F(3))) u(y); endmodule
module diff(output [15:0] a, b); m1 u(a); m2 v(b); endmodule
