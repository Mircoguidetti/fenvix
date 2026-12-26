module g1i(input clk, input [2:0] n, input [1:0] d, output logic [1:0][4:0] v); always_ff @(posedge clk) for (int g = 0; g < 2; g++) if (n < 5) v[g][n] <= d[g]; endmodule
