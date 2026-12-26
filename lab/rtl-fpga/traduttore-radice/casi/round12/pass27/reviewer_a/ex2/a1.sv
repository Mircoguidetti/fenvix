module a1(input clk, input [2:0] n, input [7:0] d, output logic [5:0][4:0] b);
  for (genvar g = 0; g < 3; g++) always_ff @(posedge clk) if (n < 4 && d[g]) b[g][n +: 2] <= d[4:3];
endmodule
