module b12_clk_inv_always_comb(input clk, input [3:0] d, output reg [3:0] q, output reg [3:0] r);
reg k; always @* k = ~clk; always @(posedge k) q <= d; always @(negedge k) r <= q;
endmodule
