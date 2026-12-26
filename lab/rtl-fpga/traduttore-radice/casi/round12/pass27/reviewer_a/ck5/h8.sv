module h8(input clk, input [7:0] d, output logic [7:0] q); wire l = clk ? d[0] : d[1]; always_ff @(negedge clk iff l) q <= d; endmodule
