module t #(parameter N = 20, W = 13) (input logic clk, rst, input logic [N-1:0] c, v, input logic [1:0] off, b, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] o, p, q, output logic [W-1:0] x);
  logic [3:0][N-1:0][W-1:0] m; logic [N-1:0][W-1:0] a [3], h [3];
  always_ff @(posedge clk) begin
    for (int k = 0; k < N; k++) begin if (rst) m[b][k] <= '0; if (v[k]) m[{c[k], b[0]}][k] <= d[k]; else if (c[k]) m[b ^ 2'd1][k][6:0] <= d[k][6:0]; end o <= m[off];
    a[0] <= d; for (int s = 0; s < 2; s++) begin for (int k = 0; k < N; k++) a[s+1][k][0] <= 1'b0; for (int k = 0; k < N/2; k++) begin if (a[s][k][0]) a[s+1][2*k + 32'(a[s][k][s+1])] <= a[s][k]; if (a[s][k+N/2][0]) a[s+1][2*k + 32'(a[s][k+N/2][s+1])] <= a[s][k+N/2] ^ 13'h100; end end p <= a[2];
  end
  always_comb begin h[0] = d; for (int s = 0; s < 2; s++) begin h[s+1] = h[s]; for (int k = 0; k < N; k++) if (v[k]) begin h[s+1][(k + 32'(c[k])*3) % N] = h[s][k] + h[s+1][k]; if (s == 1 && c[k]) h[s+1][k ^ 1][4:1] = off + b; end end q = h[2]; x = h[1][{3'd2, b}]; end
endmodule
