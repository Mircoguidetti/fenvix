module s9(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic [7:0] dead; always_ff @(posedge en) dead <= dead;
logic l; always_latch if (en) l = a[0];
always_ff @(posedge clk iff l) q <= q + 1;
assign r = q;
endmodule
