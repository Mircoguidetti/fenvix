module rb(input clk, input [2:0] i, input [7:0] d, output logic [31:0] v); for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) v[g*8 + i] <= d[g]; endmodule
