// t - clk=2
module t(input clk, rst, input [7:0] d, input en, output [7:0] q); reg [7:0] p[0:3]; integer k; always @(posedge clk) begin if(en) begin p[0]=d; end for(k=3;k>0;k=k-1) p[k]=p[k-1]+1; if(rst) for(k=0;k<4;k=k+1) p[k]=0; end assign q=p[3]; endmodule
