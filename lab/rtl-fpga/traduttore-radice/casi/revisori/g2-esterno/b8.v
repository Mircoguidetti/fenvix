module t(input clk, input [3:0] d, output reg [3:0] q); supply1 v; supply0 g; tri1 u; wire n; always @(posedge clk) q <= {v,g,u,n} ^ d; endmodule
