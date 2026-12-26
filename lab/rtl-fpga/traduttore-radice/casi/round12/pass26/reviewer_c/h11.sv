module h11(input clk, en, input [7:0] a, b, output logic [7:0] q, r, s);
default clocking cb @(posedge clk); endclocking logic [7:0] x; always_ff @(posedge en) x <= a; always_ff @(posedge clk) begin q <= x; r <= $past(x); end always_ff @(negedge en) s <= q;
endmodule
