module x1(input clk, input [2:0] n, input [1:0] r, input [7:0] d, output logic [7:0] v [4][6]);
  for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) if (n <= 5 && d[g]) v[g][n] <= d;
endmodule
