module sys32 #(N=32)(input clk,rst,input en,input [N-1:0][7:0] a,b,output logic [N-1:0][31:0] o,input [4:0] s);
 logic signed [7:0] h[N][N],v[N][N]; logic signed [31:0] acc[N][N];
 always_ff @(posedge clk) if(rst) for(int i=0;i<N;i++) for(int j=0;j<N;j++) begin h[i][j]<=0; v[i][j]<=0; acc[i][j]<=0; end
  else if(en) for(int i=0;i<N;i++) for(int j=0;j<N;j++) begin h[i][j]<= j==0?a[i]:h[i][j-1]; v[i][j]<= i==0?b[j]:v[i-1][j]; acc[i][j]<=acc[i][j]+(j==0?$signed(a[i]):h[i][j-1])*(i==0?$signed(b[j]):v[i-1][j]); end
 always_comb for(int j=0;j<N;j++) o[j]=acc[s][j];
endmodule
