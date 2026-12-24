module l06_inv_gate(input clk, input [3:0] d, output reg [3:0] q, r); wire a, b; not (a, clk); buf (b, clk); always @(posedge a) q <= d; always @(posedge b) r <= q; endmodule
