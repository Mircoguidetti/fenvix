module t #(parameter CH = 64, WMAX = 32, K = 3) (input logic clk, rst_n, v, sof, avg, input logic [5:0] width, input logic signed [CH-1:0][7:0] px, output logic signed [CH-1:0][7:0] o, output logic ov);
  logic signed [7:0] lb [K-1][WMAX][CH]; logic signed [7:0] win [K][K][CH]; logic [5:0] x, y; logic v1, v2; logic [5:0] x1, y1;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x <= 0; y <= 0; v1 <= 0; x1 <= 0; y1 <= 0; ov <= 0; end else begin v1 <= v; ov <= v1 && x1 >= K-1 && y1 >= K-1; if (v) begin x1 <= sof ? '0 : x; y1 <= sof ? '0 : y; if (sof) begin x <= 1; y <= 0; end else if (x == width - 1) begin x <= '0; y <= y + (y != '1); end else x <= x + 1; end end
  logic [4:0] xa; assign xa = sof ? '0 : x[4:0];
  always_ff @(posedge clk) if (v) for (int c = 0; c < CH; c++) begin lb[0][xa][c] <= px[c]; for (int k = 1; k < K-1; k++) lb[k][xa][c] <= lb[k-1][xa][c];
    for (int r = 0; r < K; r++) for (int s = 1; s < K; s++) win[r][s][c] <= win[r][s-1][c]; win[0][0][c] <= px[c]; for (int r = 1; r < K; r++) win[r][0][c] <= lb[r-1][xa][c]; end
  for (genvar c = 0; c < CH; c++) begin : g logic signed [7:0] m; logic signed [11:0] s;
    always_comb begin m = win[0][0][c]; s = '0; foreach (win[r, k]) begin if (win[r][k][c] > m) m = win[r][k][c]; s += win[r][k][c]; end end
    always_ff @(posedge clk) if (v1) o[c] <= avg ? 8'((20'(s) * 20'sd57 + 20'sd256) >>> 9) : m; end
endmodule
