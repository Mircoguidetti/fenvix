//C t05 clk=2
// store queue with byte forwarding from the youngest older store, L load ports
module t05 #(parameter N = 16, L = 4, B = 8)(input clk, rst_n, input sv, input [39:0] sa, input [B-1:0] sb, input [B*8-1:0] sd, input dq, input [L-1:0][39:0] la, input [L-1:0][$clog2(N):0] lt, output logic [L-1:0][B-1:0] fh, output logic [L-1:0][B*8-1:0] fd, output logic full);
  logic [36:0] a [N]; logic [B-1:0] b [N]; logic [B-1:0][7:0] d [N]; logic [$clog2(N):0] h, t; assign full = t - h == N;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h <= 0; t <= 0; end else begin if (sv & ~full) begin a[t[$clog2(N)-1:0]] <= sa[39:3]; b[t[$clog2(N)-1:0]] <= sb; d[t[$clog2(N)-1:0]] <= sd; t <= t + 1; end if (dq && h != t) h <= h + 1; end
  always_comb begin fh = '0; fd = '0; for (int l = 0; l < L; l++) for (int y = 0; y < B; y++) for (int k = 0; k < N; k++) begin automatic logic [$clog2(N):0] q = h + ($clog2(N)+1)'(k); if (k < 32'((lt[l] - h) & (2*N-1)) && a[q[$clog2(N)-1:0]] == la[l][39:3] && b[q[$clog2(N)-1:0]][y]) begin fh[l][y] = 1; fd[l][8*y +: 8] = d[q[$clog2(N)-1:0]][y]; end end end
endmodule
