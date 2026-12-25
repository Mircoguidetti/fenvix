module n6(input clk, input [7:0] d, input [6:0] k, input h, output logic [7:0] y, output logic [7:0] z);
  logic p [128]; logic q [4][32];
  always_ff @(posedge clk) for (int i = 0; i < 4; i++) for (int j = 0; j < 32; j++) begin q[i][j] <= q[(i+1)%4][31-j] ^ h; p[i*32+j] <= q[i][j]; end
  assign y = p[k]; assign z = {7'd0, q[k[1:0]][k[6:2]]};
endmodule
