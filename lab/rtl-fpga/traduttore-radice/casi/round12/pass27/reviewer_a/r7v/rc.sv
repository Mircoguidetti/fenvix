module rc(input clk, input [2:0] i, input [7:0] d, output logic [3:0][5:0] v); for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) if (i < 6) v[g][i] <= d[g]; endmodule
