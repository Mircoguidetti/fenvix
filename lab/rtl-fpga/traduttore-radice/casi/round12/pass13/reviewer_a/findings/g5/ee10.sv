module ee10(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] c; logic r = 1; initial r = 1;
 always @(posedge r) begin c = c + 1; end always_ff @(posedge clk) y <= c + a; endmodule
