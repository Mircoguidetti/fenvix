module kk(input w, z, output logic [7:0] y); always @(w) y = 5; endmodule module m2(input a, output [7:0] y0); wire w = a & ~a; kk u0(w, 0, y0); endmodule
