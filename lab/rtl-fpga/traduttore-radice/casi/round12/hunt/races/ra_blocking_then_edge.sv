module ra_blocking_then_edge(input clk, input [7:0] a, output logic [7:0] q, r); logic p; always @(posedge clk) begin p = 0; p = a[0]; q = a; end always @(posedge p) r <= q + 1; endmodule
