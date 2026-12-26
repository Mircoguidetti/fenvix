module fe(input clk, input [2:0] i, input [7:0] d, output logic [47:0] v); for (genvar g = 0; g < 2; g++) always_ff @(posedge clk) if (i < 6) v[(g*6 + i)*4 +: 4] <= d[3:0] + g; endmodule
