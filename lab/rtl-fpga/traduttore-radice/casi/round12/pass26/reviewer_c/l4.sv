module l4(input clk, b0, input [7:0] a, b, output logic [7:0] q, r, s);
logic [1:0] sel; logic [1:0] g; always_latch if (!clk) g[0] = sel == 0; always_latch if (!b0) g[1] = sel == 1;
always_ff @(posedge clk) sel <= a[1:0]; wire ck = (clk & g[0]) | (b0 & g[1]); always_ff @(posedge ck) q <= q + 1; always_ff @(negedge ck) r <= r + q;
assign s = {8{ck}};
endmodule
