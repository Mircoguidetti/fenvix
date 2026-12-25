module k14 #(parameter N=32, W=16)(input clk, input [N-1:0][W-1:0] x, w, output logic [W-1:0] y [N], output logic [N*W-1:0] z);
 logic [W-1:0] t [N][N];
 always_ff @(posedge clk) begin for (int i=0;i<N;i++) for (int j=0;j<N;j++) t[i][j] <= x[i] * w[j]; for (int i=0;i<N;i++) y[i] <= t[i][i] + t[i][(i+1)%N]; for (int i=0;i<N*W;i++) z[i] <= t[i/W][i%N][i%W]; end
endmodule
