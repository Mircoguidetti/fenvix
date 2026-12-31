module g01(input logic clk, input logic [2:0] r, j, k, input logic d, output logic [4:0][4:0][4:0] t);
  always_ff @(posedge clk) if (j < 5 && k < 5) t[r][j][k] <= d;
endmodule
