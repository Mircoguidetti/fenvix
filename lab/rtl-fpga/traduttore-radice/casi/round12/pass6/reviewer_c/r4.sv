module dec(input [1:0] i, input a, output logic [3:0] r); always_comb begin r = '0; r[i] = a; end endmodule
module r4(input [1:0] i, j, input a, b, output [1:0][3:0] r);
  dec d0(i, a, r[0]); dec d1(j, b, r[1]);
endmodule
