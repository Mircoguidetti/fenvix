// t - clk=2
module t(input clk, input [2:0] i, j, input a, b, output reg [7:0] c0, output reg [31:0] h); reg [7:0] cnt[0:7]; integer k; initial for(k=0;k<8;k=k+1) cnt[k]=k*3; always @(posedge clk) begin if(a) cnt[i]<=cnt[i]+1; if(b) cnt[j]<=cnt[j]-1; if(a&&b&&i==j) cnt[i]<=cnt[i]; c0<=cnt[0]; h<={cnt[3],cnt[2],cnt[1],cnt[0]}; end endmodule
