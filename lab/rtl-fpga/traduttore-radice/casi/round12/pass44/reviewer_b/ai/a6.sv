module a6 #(parameter N=8)(input clk, input [N-1:0][15:0] d, output logic [N-1:0][15:0] q);
 // bitonic / odd-even sort
 logic [N-1:0][15:0] s; logic [15:0] t;
 always_comb begin s=d; t='0; for (int p=0;p<N;p++) for (int i=p%2;i+1<N;i+=2) if (s[i]>s[i+1]) begin t=s[i]; s[i]=s[i+1]; s[i+1]=t; end end
 always_ff @(posedge clk) q<=s;
endmodule
