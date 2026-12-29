// matmul 8x8x8 combinational with register arrays, transposer, 3 loops
module b3 #(N=8)(input clk,input [N-1:0][N-1:0][7:0] a,b,input v,output logic signed [N-1:0][N-1:0][19:0] c,output logic [N-1:0][N-1:0][7:0] t);
 logic signed [19:0] s[N][N]; always_comb for(int i=0;i<N;i++) for(int j=0;j<N;j++) begin s[i][j]='0; for(int k=0;k<N;k++) s[i][j]+=20'($signed(a[i][k])*$signed(b[k][j])); end
 always_ff @(posedge clk) if(v) for(int i=0;i<N;i++) for(int j=0;j<N;j++) begin c[i][j]<=s[i][j]; t[j][i]<=a[i][j]; end endmodule
