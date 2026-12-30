// transpose buffer 64x64 bytes, two banks, written by rows and read by columns, then the other way (direction changes at each block)
module e03 #(parameter N = 64) (input logic clk, rst_n, iv, input logic [N-1:0][7:0] d, output logic ov, output logic [N-1:0][7:0] q);
  logic [7:0] m [2][N][N]; logic [1:0] dir; logic bk; logic [$clog2(N)-1:0] k; logic [1:0] fl;
  always_ff @(posedge clk) if (iv) for (int i = 0; i < N; i++) if (dir[bk]) m[bk][i][k] <= d[i]; else m[bk][k][i] <= d[i];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin k <= 0; bk <= 0; dir <= 0; fl <= 0; end
    else if (iv) begin k <= k + 1; if (&k) begin k <= 0; bk <= ~bk; fl[bk] <= 1; dir[~bk] <= ~dir[~bk]; end end
  always_comb begin ov = iv & fl[~bk]; for (int i = 0; i < N; i++) q[i] = dir[~bk] ? m[~bk][k][i] : m[~bk][i][k]; end
endmodule
