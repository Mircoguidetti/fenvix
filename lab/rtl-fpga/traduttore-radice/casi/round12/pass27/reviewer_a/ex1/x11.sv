module x11(input clk, input [2:0] n, m, input [7:0] d, output logic [7:0] v [2][3][5]);
  for (genvar g = 0; g < 2; g++) for (genvar h = 0; h < 3; h++) always_ff @(posedge clk) if (n < 5 && m == h) v[g][h][n] <= d ^ g;
endmodule
