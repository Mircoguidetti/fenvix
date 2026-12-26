module p1(input clk, input [1:0] a, input [3:0] d, output logic [15:0] q); logic [3:0][3:0] t; always_ff @(posedge clk) t[a][3] <= d[0]; assign q = t; endmodule
