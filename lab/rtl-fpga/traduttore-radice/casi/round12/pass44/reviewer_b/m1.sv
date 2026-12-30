module kk(input w, z, output logic [7:0] y); always @(w or posedge z) y = 5; endmodule module m1(input a, output [7:0] y0); kk u0(1'b0, 1'b0, y0); endmodule
