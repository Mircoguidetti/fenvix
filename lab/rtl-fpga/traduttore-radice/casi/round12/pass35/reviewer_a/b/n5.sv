module t(input clk, input [2:0] s, input [7:0] a, output reg [7:0] q); reg [0:7][7:0] m; integer i; always @(posedge clk) begin m[s]<=a; for(i=0;i<7;i=i+1) if (s==i) q<=m[i+1]; end endmodule
