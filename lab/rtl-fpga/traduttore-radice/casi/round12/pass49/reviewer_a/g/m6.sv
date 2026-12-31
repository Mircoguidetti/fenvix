//TOP top
module top(input [1:0] r, input [1:0] j, input [3:0] a, output logic [47:0] g, h);
  logic [3:0] m [4][3]; logic [3:0] n [4][3];
  always_comb begin for (int x = 0; x < 4; x++) for (int y = 0; y < 3; y++) m[x][y] = 4'(x); m[r][j] = a; for (int x = 0; x < 4; x++) for (int y = 0; y < 3; y++) g[x*12+y*4 +: 4] = m[x][y]; end
  always_comb begin for (int x = 0; x < 4; x++) for (int y = 0; y < 3; y++) h[x*12+y*4 +: 4] = 4'(x); if (j < 3) h[r*12 + j*4 +: 4] = a; end
endmodule
