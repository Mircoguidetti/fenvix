// conv line buffer, 3x3 window, 64 wide lines of 512 words, 16 channels, max pool
module t #(CH=16, W=8, L=512, K=3)(input logic clk, rst_n, v, input logic signed [CH-1:0][W-1:0] px, input logic signed [K*K-1:0][W-1:0] kn [CH], input logic [8:0] len, output logic ov, output logic signed [CH-1:0][23:0] y, output logic signed [CH-1:0][W-1:0] mx);
  logic [CH*W-1:0] lb [K-1][L]; logic [8:0] col; logic signed [W-1:0] win [CH][K][K]; logic [CH*W-1:0] rd [K]; logic [2:0] vv;
  always_ff @(posedge clk) if (v) begin rd[0] <= px; for (int k = 0; k < K-1; k++) rd[k+1] <= lb[k][col]; end
  always_ff @(posedge clk) if (vv[0]) begin lb[0][col] <= rd[0]; lb[1][col] <= rd[1]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin col <= 0; vv <= 0; end else begin vv <= {vv[1:0], v}; if (v) col <= col == len ? 0 : col + 1; end
  always_ff @(posedge clk) if (vv[0]) for (int c = 0; c < CH; c++) for (int i = 0; i < K; i++) begin for (int j = 0; j < K-1; j++) win[c][i][j] <= win[c][i][j+1]; win[c][i][K-1] <= rd[i][c*W +: W]; end
  always_ff @(posedge clk) begin ov <= vv[1]; for (int c = 0; c < CH; c++) begin automatic logic signed [23:0] s = 0; automatic logic signed [W-1:0] m = {1'b1, {W-1{1'b0}}}; for (int i = 0; i < K; i++) for (int j = 0; j < K; j++) begin s += win[c][i][j] * $signed(kn[c][i*K+j]); if (win[c][i][j] > m) m = win[c][i][j]; end y[c] <= s; mx[c] <= m; end end
endmodule
