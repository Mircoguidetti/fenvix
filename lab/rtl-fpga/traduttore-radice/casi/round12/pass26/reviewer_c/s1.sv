module s1(input clk, input f, input [7:0] a, output logic [7:0] q, r);
logic l; always_latch if (!clk) l = f;
always_ff @(posedge clk iff l) q <= q + a;
always_ff @(negedge clk iff (l & q[0])) r <= r ^ a;
endmodule
