module kk(input w, z, output logic [7:0] y); always @(w or posedge z) y = 5; endmodule module m5(input a, output [7:0] y0); wire w = a & ~a; kk u0(w, 1'b0, y0); endmodule
