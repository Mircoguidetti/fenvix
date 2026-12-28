module sortnet #(parameter N=16,W=8)(input clk, input [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
 logic [N-1:0][W-1:0] s; always_comb begin s=d; for(int i=0;i<N;i++) for(int j=i&1;j<N-1;j+=2) if(s[j]>s[j+1]) begin automatic logic [W-1:0] t=s[j]; s[j]=s[j+1]; s[j+1]=t; end end always_ff @(posedge clk) q<=s;
endmodule
