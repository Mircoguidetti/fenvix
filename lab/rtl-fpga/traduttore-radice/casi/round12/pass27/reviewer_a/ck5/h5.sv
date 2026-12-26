module h5(input clk, input [7:0] d, output logic [7:0] q); logic en; always_ff @(posedge clk) en <= d[0]; always_ff @(posedge clk iff en) q <= d; endmodule
