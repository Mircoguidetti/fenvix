module k10(input clk, en, f, input [7:0] a, output logic [7:0] q, r);
always @(edge clk iff en) q <= q + a;
logic s; always @(posedge clk iff en) s <= f; always @(posedge s) r <= r + a;
endmodule
