module f10(input clk, c2, input [7:0] d, output logic [7:0] q, r); always_ff @(posedge clk iff c2) q <= d; always_ff @(posedge c2 iff !clk) begin r <= d; end endmodule
