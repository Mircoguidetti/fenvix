module t7 #(parameter N=32,W=16)(input clk, input [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q); logic [N-1:0][W-1:0] s [0:N];
 always_comb begin s[0]=d; for (int r=0;r<N;r++) begin s[r+1]=s[r]; for (int i=r%2;i+1<N;i+=2) if (s[r][i]>s[r][i+1]) begin s[r+1][i]=s[r][i+1]; s[r+1][i+1]=s[r][i]; end end end always_ff @(posedge clk) q<=s[N]; endmodule
