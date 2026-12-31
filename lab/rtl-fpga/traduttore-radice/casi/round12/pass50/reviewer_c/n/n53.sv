module n53 (input logic clk, input logic [1:0][1:0][7:0] d, output logic [1:0][1:0][7:0] o);
  logic [1:0][1:0][1:0][7:0] t;
  always_ff @(posedge clk) for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) for (int c = 0; c < 2; c++) t[i][j][c] <= j == 0 ? d[i][c] : t[i][j-1][c][0];
  assign o = t[1];
endmodule
