// transposer 32x32x8 with row/col modes, register array, double buffer
module t1 #(parameter N=32)(input clk, input we, input md, input bk, input [4:0] i, j, input [N-1:0][7:0] d, output logic [N-1:0][7:0] q);
 logic [7:0] m [2][N][N];
 always_ff @(posedge clk) if (we) for (int k=0;k<N;k++) if (md) m[bk][i][k]<=d[k]; else m[bk][k][i]<=d[k];
 always_ff @(posedge clk) for (int k=0;k<N;k++) q[k]<=md?m[~bk][k][j]:m[~bk][j][k];
endmodule
