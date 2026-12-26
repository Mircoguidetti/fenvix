module x9(input clk, input [2:0] n, m, input [7:0] d, output logic [0:3][0:4] b);
  for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) begin if (n < 5) b[g][n] <= d[g]; end
endmodule
