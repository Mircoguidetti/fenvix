module kk(input w, z, output logic [7:0] y); always @(posedge z) y = 5; endmodule module m3(input a, output [7:0] y0); wire w = a & ~a; kk u0(w, w, y0); endmodule
