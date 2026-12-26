// t - clk=2
module t(input clk, input [7:0][7:0] d, output logic [7:0][7:0] q, output logic [2:0] mi);
 logic [7:0][7:0] s; always_comb begin s=d; for(int i=0;i<8;i++) for(int j=0;j<7-i;j++) if(s[j]>s[j+1]) begin automatic logic [7:0] x=s[j]; s[j]=s[j+1]; s[j+1]=x; end end
 always_ff @(posedge clk) begin q<=s; mi<=0; for(int i=7;i>=0;i--) if(d[i]==s[0]) mi<=3'(i); end
endmodule
