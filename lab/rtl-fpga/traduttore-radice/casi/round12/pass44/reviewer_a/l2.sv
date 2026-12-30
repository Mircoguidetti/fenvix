module sub(input k, input [7:0] d, output logic [7:0] y); always @(k) y = d ^ {8{k}}; endmodule
module l2(input [1:0] a, input [1:0][7:0] d, output [1:0][7:0] y);
 sub u0(a[0], d[0], y[0]); sub u1(1'b1, d[1], y[1]);
endmodule
