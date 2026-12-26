module p2(input clk, input [1:0] a, input [3:0] d, output logic [15:0] q); logic [3:0][3:0] t; always_ff @(posedge clk) t[a][1:0] <= d[1:0]; assign q = t; endmodule
