// t - clk=2
module t(input clk, input [7:0] d, input st, output reg [3:0] n, output reg [7:0] s, output reg b); reg [7:0] t; integer k; always @(posedge clk) begin t=d; k=0; while(k<8 && t[0]==0) begin t=t>>1; k=k+1; end n<=k; k=0; repeat(4) begin k=k+t[1:0]; t=t>>2; end s<=k; b<=0; for(k=0;k<8;k=k+1) begin if(d[k]&&st) b<=k[0]; end end endmodule
