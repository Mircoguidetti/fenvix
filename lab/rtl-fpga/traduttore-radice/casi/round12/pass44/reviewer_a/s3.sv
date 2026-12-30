// transpose buffer two banks, write rows, read columns, 32x32x16 in one packed array, wdata wide, with valid bits
module s3 #(parameter N=64, W=16)(input clk, rst_n, input wv, input [N-1:0][W-1:0] wd, output logic wr, output logic rv, output logic [N-1:0][W-1:0] rd, input rr);
 logic [1:0][N-1:0][N-1:0][W-1:0] buf_; logic wb, rb; logic [1:0] full; logic [$clog2(N)-1:0] wa, ra;
 assign wr = !full[wb]; assign rv = full[rb];
 always_comb for (int i=0;i<N;i++) rd[i] = buf_[rb][i][ra];
 always_ff @(posedge clk) if (wv && wr) buf_[wb][wa] <= wd;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wb<=0; rb<=0; full<=0; wa<=0; ra<=0; end else begin
  if (wv&&wr) begin wa<=wa+1; if (&wa) begin full[wb]<=1; wb<=~wb; end end
  if (rv&&rr) begin ra<=ra+1; if (&ra) begin full[rb]<=0; rb<=~rb; end end end
endmodule
