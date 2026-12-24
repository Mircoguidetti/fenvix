module l05_inv_tern(input clk, input [3:0] d, output reg [3:0] q, r); wire a = clk ? 1'b0 : 1'b1; always @(posedge a) q <= d; always @(posedge clk) r <= q; endmodule
