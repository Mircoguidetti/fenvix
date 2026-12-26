module l9(input clk, en, input [7:0] a, b, output logic [7:0] q, r, s);
logic t, u, v; always_ff @(posedge clk) t <= t ^ a[0]; always_ff @(posedge en) begin u <= t; v <= u; end wire p = u ^ v;
always_ff @(posedge en) if (p) q <= a; always @(posedge p) r <= r + 1; always @(negedge p iff en) s <= s + 1;
endmodule
