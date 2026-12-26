module s10(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic l = 1; always_latch if (en) l = 1; logic k; always_latch if (!en) k = l;
always_ff @(posedge k) q <= q + 1;
always_ff @(posedge clk iff k) r <= r + 1;
endmodule
