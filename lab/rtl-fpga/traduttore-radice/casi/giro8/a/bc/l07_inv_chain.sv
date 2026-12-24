module l07_inv_chain(input clk, input [3:0] d, output reg [3:0] q, r); wire a = ~clk, b = ~a, c = ~b; always @(posedge c) q <= d; always @(posedge b) r <= q; endmodule
