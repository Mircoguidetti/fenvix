module p7(input clk, input [2:0] a, input [3:0] d, output logic [63:0] q); logic [7:0][7:0] t; always_ff @(posedge clk) begin t[a][3:0] <= d; t[a][7] <= 1; end assign q = t; endmodule
