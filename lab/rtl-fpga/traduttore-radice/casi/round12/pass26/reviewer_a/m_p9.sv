module p9(input clk, input [1:0] a, input [3:0] d, output logic [15:0] q); logic [3:0][3:0] t; always_ff @(posedge clk) begin t[2][a] <= d[0]; t[1][a[0]] <= d[1]; end assign q = t; endmodule
