// transpose buffer 32x32 bytes, written by rows and read by columns, ping-pong
module t #(N=32, W=8)(input logic clk, rst, v, input logic [N-1:0][W-1:0] d, output logic ov, output logic [N-1:0][W-1:0] q);
  logic [W-1:0] b [N][N]; logic dir; logic [4:0] c; logic f;
  always_ff @(posedge clk) if (rst) begin dir <= 0; c <= 0; f <= 0; end else if (v) begin c <= c + 1; if (c == N-1) begin dir <= ~dir; f <= 1; end end
  always_ff @(posedge clk) if (v) for (int i = 0; i < N; i++) if (dir) b[i][c] <= d[i]; else b[c][i] <= d[i];
  always_ff @(posedge clk) begin ov <= v & f; for (int i = 0; i < N; i++) q[i] <= dir ? b[i][c] : b[c][i]; end
endmodule
