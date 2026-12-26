module k1(input clk, f, input [7:0] a, output logic [7:0] q, r);
logic l; always_latch if (clk) l = f; logic [7:0] dead; always @(posedge clk) dead <= dead;
always @(posedge l) q <= q + a; always @(negedge l iff a[0]) r <= r + 1;
endmodule
