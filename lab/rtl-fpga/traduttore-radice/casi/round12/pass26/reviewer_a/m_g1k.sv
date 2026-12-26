module g1k(input clk, input [2:0] n, input [2:0] d, output logic [2:0][4:0] v); for (genvar g = 0; g < 3; g++) begin : l assign v[g] = n < 5 ? 5'(d[g]) << n : '0; end endmodule
