module p8(input clk, input [1:0] a, input [3:0] d, output logic [15:0] q); logic [3:0][3:0] t; always_comb begin t = '0; t[a][3] = d[0]; end always_ff @(posedge clk) q <= t; endmodule
