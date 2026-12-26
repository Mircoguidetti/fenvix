module x7(input clk, input [2:0] n, input [7:0] d, output logic [3:0][4:0] b);
  for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) begin automatic logic [2:0] k = n; if (k < 5) b[g][k] <= d[g]; end
endmodule
