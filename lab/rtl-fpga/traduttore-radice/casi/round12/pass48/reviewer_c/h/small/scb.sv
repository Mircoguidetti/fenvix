module t #(parameter P = 3, D = 4, N = 8, W = 16) (input logic clk, rst, input logic [P-1:0] v, input logic [P-1:0][$clog2(D)-1:0] r, input logic [P-1:0][$clog2(N)-1:0] c, input logic [P-1:0][W-1:0] d, input logic [$clog2(D)-1:0] ra, output logic [N-1:0][W-1:0] q);
  logic [N-1:0][W-1:0] m [D], n [D]; always_comb begin n = m; for (int i = 0; i < P; i++) if (v[i]) n[r[i]][c[i]] = n[r[i]][c[i]] + d[i]; end
  always_ff @(posedge clk) if (rst) m <= '{default: '0}; else m <= n; assign q = m[ra];
endmodule
