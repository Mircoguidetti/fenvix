module kk(input w, z, output logic [7:0] y);
 always @(w or posedge z) y = 5;
endmodule
module n1(input a, b, output [7:0] y0);
 wire w = a & ~a, z = 0;
 kk u0(w, z, y0);
endmodule
