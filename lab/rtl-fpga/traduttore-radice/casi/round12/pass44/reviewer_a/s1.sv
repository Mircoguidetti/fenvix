// conv line buffer + window: 3 rows x 64 cols x 8 bit x 16 channels, sliding window, packed
module s1 #(parameter C=128, K=5, CH=4, W=8)(input clk, rst_n, input vld, input [$clog2(C)-1:0] col, input [CH-1:0][W-1:0] px, output logic [K-1:0][K-1:0][CH-1:0][W-1:0] win, output logic wv);
 logic [K-2:0][C-1:0][CH-1:0][W-1:0] lb;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin lb<='0; win<='0; wv<=0; end else begin wv<=vld; if (vld) begin
  for (int k=0;k<K-1;k++) lb[k][col] <= k==K-2 ? px : lb[k+1][col];
  for (int r=0;r<K;r++) for (int c=0;c<K;c++) for (int h=0;h<CH;h++) win[r][c][h] <= c==K-1 ? (r==K-1 ? px[h] : lb[r][col][h]) : win[r][c+1][h]; end end
endmodule
