module t(input clk, input [3:0] a, output [3:0] y); for (genvar g=0; g<4; g++) begin : G logic r; always_ff @(posedge clk) r <= a[g]; end assign y = {G[0].r, G[1].r, G[2].r, G[3].r}; endmodule
