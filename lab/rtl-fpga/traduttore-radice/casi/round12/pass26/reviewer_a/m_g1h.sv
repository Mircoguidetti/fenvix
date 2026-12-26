module lane(input clk, input [2:0] n, input d, output logic [4:0] v); always_ff @(posedge clk) if (n < 5) v[n] <= d; endmodule
module g1h(input clk, input [2:0] n, input [1:0] d, output logic [1:0][4:0] v); for (genvar g = 0; g < 2; g++) lane u(clk, n, d[g], v[g]); endmodule
