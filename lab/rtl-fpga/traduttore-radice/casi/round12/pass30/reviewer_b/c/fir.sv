// t - clk=2
module t(input clk, input rst, input signed [11:0] x, input ld, input [2:0] ca, input signed [9:0] cd, output reg signed [15:0] y, output reg sat);
 reg signed [11:0] dl[0:7]; reg signed [9:0] c[0:7]; reg signed [25:0] acc; integer i;
 always @(posedge clk) begin if(ld) c[ca]<=cd; dl[0]<=x; for(i=1;i<8;i=i+1) dl[i]<=dl[i-1]; if(rst) begin acc<=0; y<=0; sat<=0; end else begin : s reg signed [25:0] t; t=0; for(i=0;i<8;i=i+1) t=t+dl[i]*c[i]; acc<=t; if(acc>>>6 > 26'sd32767) begin y<=16'sh7fff; sat<=1; end else if((acc>>>6) < -26'sd32768) begin y<=-16'sd32768; sat<=1; end else begin y<=acc>>>6; sat<=0; end end end
endmodule
