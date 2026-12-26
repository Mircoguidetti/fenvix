module p5(input clk, input [1:0] a, b, input [3:0] d, output logic [15:0] q); logic [3:0][3:0] t; always_ff @(posedge clk) t[a][b] <= d[0]; assign q = t; endmodule
