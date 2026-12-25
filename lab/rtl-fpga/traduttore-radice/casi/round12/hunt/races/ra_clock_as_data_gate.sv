module ra_clock_as_data_gate(input clk, input e, input [7:0] a, output logic [7:0] q); wire g = clk & e; wire [7:0] w = g ? a : ~a; always_ff @(posedge g) q <= w; endmodule
