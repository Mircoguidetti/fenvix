module g1f(input clk, input [2:0] n, input [7:0] d, output logic [7:0] v [3][6]); for (genvar g = 0; g < 3; g++) always_ff @(posedge clk) if (n <= 5 && d[g]) v[g][n] <= d; endmodule
