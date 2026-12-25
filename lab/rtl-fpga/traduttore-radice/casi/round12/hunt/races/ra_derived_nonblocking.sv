module ra_derived_nonblocking(input clk, input [7:0] a, output logic [7:0] q, r); logic c; always @(posedge clk) begin c <= ~c; q <= a; end always @(posedge c) r <= q; endmodule
