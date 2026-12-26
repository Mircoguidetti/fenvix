module z6(input clk, b0, input [7:0] a, output logic [7:0] q, r, s);
logic t; always_ff @(posedge clk) t <= ~t; wire c2 = t; logic [7:0] x; always_ff @(posedge c2) x <= x + a; always_ff @(posedge b0) q <= x; always_ff @(posedge clk) r <= x; wire g = b0 & t; always_ff @(negedge g) s <= s + 1;
endmodule
