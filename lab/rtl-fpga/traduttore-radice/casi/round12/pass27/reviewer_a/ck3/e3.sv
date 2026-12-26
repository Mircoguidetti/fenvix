module e3(input clk, c2, c3, input [7:0] d, output logic [7:0] q, r, s); always_ff @(posedge clk) q <= d; always_ff @(posedge c2) r <= q; always_ff @(posedge c3 iff c2) s <= r; endmodule
