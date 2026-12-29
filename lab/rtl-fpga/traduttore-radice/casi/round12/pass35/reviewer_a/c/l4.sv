module t(input clk, input [2:0] n, input [31:0] v, output reg [3:0] q); int k; always_comb k=n; always @(posedge clk) q<=v[k*4+:4]; endmodule
