module x12(input clk, input [2:0] n, m, input [7:0] d, output logic [7:0] v [2][3][5]);
  for (genvar g = 0; g < 2; g++) always_ff @(posedge clk) if (n < 5 && m < 3) v[g][m][n][m +: 2] <= d[1:0] ^ g;
endmodule
