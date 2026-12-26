module g1e(input clk, input [2:0] n, input [7:0] d, output logic [2:0][5:0][7:0] v); for (genvar g = 0; g < 3; g++) always_ff @(posedge clk) if (n <= 5 && d[g]) v[g][n] <= d; endmodule
