module tp #(N=16, W=8) (input clk, input st, input [N-1:0][W-1:0] in, output logic [N-1:0][W-1:0] out, input rst); // transposer with two banks and direction
 logic [W-1:0] b [2][N][N]; logic [$clog2(N)-1:0] k; logic s, dir; always_ff @(posedge clk) if (rst) begin k <= 0; s <= 0; dir <= 0; end else if (st) begin k <= k + 1; if (&k) begin s <= ~s; dir <= dir ^ s; end
  for (int i=0;i<N;i++) if (dir) b[s][i][k] <= in[i]; else b[s][k][i] <= in[i]; for (int i=0;i<N;i++) out[i] <= dir ? b[~s][k][i] : b[~s][i][k]; end
endmodule
