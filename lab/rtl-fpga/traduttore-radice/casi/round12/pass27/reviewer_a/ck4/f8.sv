module f8(input clk, c2, input [7:0] d, output logic [7:0] q, r); always_ff @(posedge clk) q <= d; always_ff @(posedge c2) begin r <= r; end endmodule
