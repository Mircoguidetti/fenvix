module v11(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic l1 = 1, l2 = 1; always_latch if (en) l1 = a[0]; always_latch if (!en) l2 = l1;
wire g = clk & l2; always @(posedge g or posedge a[7]) if (a[7]) q <= 1; else q <= q + 3;
always @(negedge g) r <= q;
endmodule
