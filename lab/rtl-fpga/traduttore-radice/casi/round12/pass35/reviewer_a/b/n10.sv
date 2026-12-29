module t(input clk, input [3:0] s, input [31:0] a, output reg [7:0] q); reg [32:1] m; always @(posedge clk) begin m<=a; for(int i=1;i<=8;i++) q[i-1]<=m[s+i]; end endmodule
