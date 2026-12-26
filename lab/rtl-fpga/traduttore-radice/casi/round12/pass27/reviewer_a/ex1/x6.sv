module x6(input clk, input [2:0] n, input [2:0] r, input [7:0] d, output logic [5:0][4:0] b, output logic [2:0] c);
  for (genvar g = 0; g < 3; g++) always_ff @(posedge clk) if (n < 4 && d[g]) b[g][n +: 2] <= d[4:3];
  always_ff @(posedge clk) for (int i = 3; i < 6; i++) if (n < 5) b[i][n] <= d[i];
endmodule
