module ra(input clk, input [2:0] i, input [7:0] d, output logic [23:0] v); for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) if (i < 6) v[g*6 + i] <= d[g]; endmodule
