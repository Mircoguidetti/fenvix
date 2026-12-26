module g1a(input clk, input [2:0] n, input [1:0] d, output logic [1:0][4:0] v); for (genvar g = 0; g < 2; g++) always_ff @(posedge clk) if (n < 5) v[g][n] <= d[g]; endmodule
