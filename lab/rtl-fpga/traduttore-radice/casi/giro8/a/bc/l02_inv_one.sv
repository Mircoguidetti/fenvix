module l02_inv_one(input clk, input [3:0] d, output reg [3:0] q, r); wire a = !clk; always @(posedge a) q <= d; always @(negedge a) r <= q; endmodule
