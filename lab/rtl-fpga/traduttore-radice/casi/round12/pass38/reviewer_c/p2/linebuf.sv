module linebuf #(parameter K=3, L=16, W=8)(input logic clk, rst_n, v, input logic [W-1:0] px, output logic ov, output logic signed [W+5:0] y);
  logic [W-1:0] lb [K-1][L]; logic [$clog2(L)-1:0] c; logic [7:0] row; logic [W-1:0] win [K][K];
  localparam logic signed [3:0] COEF [K][K] = '{'{-1,-2,-1},'{0,0,0},'{1,2,1}};
  always_ff @(posedge clk) if (v) begin lb[0][c] <= px; for (int i=1;i<K-1;i++) lb[i][c] <= lb[i-1][c]; for (int r=0;r<K;r++) for (int k=K-1;k>0;k--) win[r][k] <= win[r][k-1]; win[0][0] <= px; for (int r=1;r<K;r++) win[r][0] <= lb[r-1][c]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= 0; row <= 0; ov <= 0; end else begin ov <= v && row >= K-1 && c >= K-1; if (v) begin c <= c+1; if (c == L-1) row <= row + 1; end end
  always_comb begin y = 0; for (int r=0;r<K;r++) for (int k=0;k<K;k++) y += COEF[r][k] * $signed({1'b0,win[r][k]}); end
endmodule
