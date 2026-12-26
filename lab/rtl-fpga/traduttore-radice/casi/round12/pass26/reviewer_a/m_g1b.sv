module g1b(input clk, input [2:0] n, input [1:0] d, output logic [1:0][4:0] v); for (genvar g = 0; g < 2; g++) always_ff @(posedge clk) v[g][n] <= d[g]; endmodule
