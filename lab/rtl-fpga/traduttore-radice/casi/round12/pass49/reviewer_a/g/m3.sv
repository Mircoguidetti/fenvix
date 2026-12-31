//TOP top
module top(input [0:0] r, input [1:0] j, input [1:0] i, input [3:0] a, output logic [23:0] g, h);
  logic [1:0][2:0][3:0] m;
  always_comb begin for (int x = 0; x < 2; x++) for (int y = 0; y < 3; y++) m[x][y] = 0; m[r][j][i] = a[0]; for (int x = 0; x < 2; x++) for (int y = 0; y < 3; y++) g[x*12+y*4 +: 4] = m[x][y]; end
  always_comb begin h = '0; if (j < 3) h[r*12 + j*4 + i] = a[0]; end
endmodule
