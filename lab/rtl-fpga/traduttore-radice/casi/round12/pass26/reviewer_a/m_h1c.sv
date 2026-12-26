module h1c(input clk, input [1:0] a, input [3:0] d, output logic [15:0] q); logic [3:0][3:0] t; always_ff @(posedge clk) begin t[a] <= d; t[a][3] <= 1'b1; end assign q = t; endmodule
