module a_port_2d(input clk, input [3:0] x [0:1][0:2], input i, input [1:0] j, output logic [3:0] y [0:2][0:1], output [3:0] z);
  always_comb for (int a = 0; a < 3; a++) for (int b = 0; b < 2; b++) y[a][b] = x[b][a]; assign z = x[i][j];
endmodule
