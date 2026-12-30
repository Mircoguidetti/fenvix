module kk(input w, z, output logic [7:0] y);
 always @(w or posedge z) y = 5;
endmodule
module n2(input a, b, output [7:0] y0, y1);
 wire w = a & ~a, z = 0;
 kk u0(w, z, y0);
 kk u1(b, z, y1);
endmodule
