// crossbar 32x32x64 with select, plus benes style butterfly
module t4 #(parameter N=32,W=64)(input clk, input [N-1:0][W-1:0] d, input [N-1:0][4:0] s, input [4:0][N/2-1:0] bs, output logic [N-1:0][W-1:0] q, output logic [N-1:0][W-1:0] b);
 always_ff @(posedge clk) for (int i=0;i<N;i++) q[i]<=d[s[i]];
 logic [W-1:0] st [6][N]; always_comb begin for (int i=0;i<N;i++) st[0][i]=d[i]; for (int l=0;l<5;l++) for (int i=0;i<N/2;i++) begin st[l+1][2*i]=bs[l][i]?st[l][i+N/2]:st[l][i]; st[l+1][2*i+1]=bs[l][i]?st[l][i]:st[l][i+N/2]; end end
 always_ff @(posedge clk) for (int i=0;i<N;i++) b[i]<=st[5][i];
endmodule
