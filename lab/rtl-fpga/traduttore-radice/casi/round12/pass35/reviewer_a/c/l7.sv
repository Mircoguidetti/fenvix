module t(input clk, input [2:0] n, input [32:1] v, output reg [3:0] q); integer k; always @(posedge clk) begin q<=0; for(k=1;k<=8;k=k+1) if(n+1==k) q<=v[k*4-:4]; end endmodule
