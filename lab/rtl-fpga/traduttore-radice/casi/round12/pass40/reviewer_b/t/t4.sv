module t4 #(parameter N=32)(input clk, rst, input wr, rd, input [N-1:0][15:0] d, output logic [N-1:0][15:0] q, output logic full); logic [15:0] m [N][N]; logic [$clog2(N)-1:0] w, r; logic dir;
 always_ff @(posedge clk) if (rst) begin w<=0; r<=0; dir<=0; full<=0; end else begin if (wr) begin for (int j=0;j<N;j++) if (dir) m[j][w]<=d[j]; else m[w][j]<=d[j]; w<=w+1; if (w==N-1) begin full<=1; dir<=~dir; end end if (rd) r<=r+1; end
 always_comb for (int j=0;j<N;j++) q[j]= dir ? m[r][j] : m[j][r]; endmodule
