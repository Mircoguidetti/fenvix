module l7(input clk, en, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] x; always_ff @(posedge clk) x <= a; always_ff @(negedge clk) q <= x + s;
always_ff @(posedge en) s <= q; always_ff @(negedge en) r <= s ^ x;
endmodule
