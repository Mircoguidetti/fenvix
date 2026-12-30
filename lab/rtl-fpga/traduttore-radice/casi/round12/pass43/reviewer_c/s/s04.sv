module s04(input clk, input [255:0] a, output logic [8:0] n, output logic [255:0] r, output logic [15:0][15:0] t); // $countones, reverse, transpose
 always_comb begin n = $countones(a); r = {<<{a}}; for (int i=0;i<16;i++) for (int j=0;j<16;j++) t[i][j] = a[j*16+i]; end endmodule
