module fa(input clk, input [1:0] i, input [7:0] d, output logic [11:0] v); for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) if (i < 3) v[g*3 + i] <= d[g]; endmodule
