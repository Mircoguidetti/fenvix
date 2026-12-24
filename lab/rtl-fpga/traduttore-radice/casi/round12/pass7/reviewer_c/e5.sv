module e5(input clk, input [2:0] i, j, input [3:0] a, b, input en, output logic [7:0][1:0][3:0] q, output [3:0] o);
  always_comb begin q = '0; q[i][0] = a; q[j][1] = b; end
  assign o = q[a[2:0]][b[0]];
endmodule
