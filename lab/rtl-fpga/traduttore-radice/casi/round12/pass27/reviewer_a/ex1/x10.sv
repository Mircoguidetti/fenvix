module x10(input clk, input [3:0] n, m, input [7:0] d, output logic [6:3][9:5] b);
  for (genvar g = 3; g < 7; g++) always_ff @(posedge clk) begin if (n >= 5 && n < 10) b[g][n] <= d[g]; end
endmodule
