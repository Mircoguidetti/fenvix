module h4(input clk, input [7:0] d, output logic [7:0] q); wire k = ~clk; always_ff @(posedge clk iff k) q <= d; endmodule
