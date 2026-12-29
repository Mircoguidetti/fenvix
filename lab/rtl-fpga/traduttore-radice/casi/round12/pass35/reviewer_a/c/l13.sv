module t(input clk, input [1:0] n, input [7:0] d, output reg [8:1][7:0] q); always @(posedge clk) for(int i=1;i<=8;i++) if (i>1) q[i]<=q[i-1]; else q[i]<=d; endmodule
