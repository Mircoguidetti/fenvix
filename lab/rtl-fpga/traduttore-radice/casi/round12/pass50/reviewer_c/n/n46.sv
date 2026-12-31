module n46 (input logic clk, input logic [3:0][7:0] d, output logic [3:0][7:0] o);
  logic [3:0][3:0][7:0] t;
  always_ff @(posedge clk) for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) t[i][j] <= j == 0 ? d[i] : t[i][j-1];
  always_comb for (int i = 0; i < 4; i++) o[i] = t[i][3];
endmodule
