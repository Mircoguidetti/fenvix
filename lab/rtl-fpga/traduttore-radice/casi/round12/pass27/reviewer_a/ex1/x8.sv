module x8(input clk, input [2:0] n, input [7:0] d, output logic [3:0][4:0] b);
  for (genvar g = 0; g < 4; g++) always_comb begin b[g] = 0; if (n < 5) b[g][n] = d[g]; end
endmodule
