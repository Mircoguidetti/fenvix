module w #(parameter logic [15:0] P = 7)(output [15:0] q); assign q = P; endmodule
module m1(output [15:0] y); function automatic logic [3:0] F(input logic [3:0] x); return x + 1; endfunction w #(.P(~F(2))) u(y); endmodule
module one(output [15:0] a); m1 u(a); endmodule
