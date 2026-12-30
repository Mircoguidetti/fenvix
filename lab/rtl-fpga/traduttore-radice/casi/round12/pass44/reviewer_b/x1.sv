module kk(input w, z, input [7:0] a, output logic [7:0] y);
 always @(w or posedge z) y = ~a;
endmodule
module x1(input x, input [7:0] a, output [7:0] y0);
 kk u0(.w(x & !x), .z(1'b0), .a(a), .y(y0));
endmodule
