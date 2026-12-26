module f9(input clk, c2, input [7:0] d, output logic [7:0] q, r); always_ff @(posedge clk iff !clk) q <= d; always_ff @(posedge c2 iff c2) begin r <= d; end endmodule
