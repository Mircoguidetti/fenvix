module ra_blocking_enable(input clk, input [7:0] a, output logic [7:0] q); logic e; wire f = ~e; always @(posedge clk) begin e = a[0]; if (f) q <= a; end endmodule
