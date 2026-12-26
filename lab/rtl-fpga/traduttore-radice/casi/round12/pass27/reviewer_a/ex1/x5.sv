module x5(input clk, input [2:0] n, input [2:0] r, input [7:0] d, output logic [5:0][4:0] b);
  for (genvar g = 0; g < 3; g++) always_ff @(posedge clk) if (n < 5 && d[g]) b[g*2+1][n] <= ~b[g*2+1][n];
  for (genvar g = 0; g < 3; g++) always_ff @(posedge clk) if (n < 5 && d[g+3]) b[g*2][n] <= d[7];
endmodule
