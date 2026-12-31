module n51 (input logic clk, input logic [1:0][1:0][7:0] d, output logic [1:0][1:0][7:0] o);
  logic [1:0][1:0][1:0][7:0] t;
  always_ff @(posedge clk) for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) for (int c = 0; c < 2; c++) if (j == 0) t[i][j][c] <= d[i][c]; else t[i][j][c] <= t[i][j-1][c];
  assign o = t[1];
endmodule
