module t(input clk, input [7:0] d, output logic [7:0] q); wire z = 0; wire nz = ~z; always_ff @(posedge clk iff nz) q <= d; endmodule
