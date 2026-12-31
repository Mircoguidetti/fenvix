//C t12 clk=2
// unaligned byte stream packer and unpacker, N bytes a beat
module t12 #(parameter N = 64, L = $clog2(N))(input clk, rst_n, input iv, input [N-1:0] ik, input [N-1:0][7:0] d, output logic ov, output logic [N-1:0][7:0] o, input [L:0] tk, output logic [N-1:0][7:0] u, output logic [L+1:0] f);
  logic [2*N-1:0][7:0] b, n; logic [L+1:0] c, k; logic [3*N-1:0][7:0] s; logic [L+1:0] sc, sk;
  always_comb begin n = b; k = c; if (ov) begin n = b >> 8*N; k = c - (L+2)'(N); end if (iv) for (int i = 0; i < N; i++) if (ik[i]) begin if (k < 2*N) n[k[L:0]] = d[i]; k++; end end
  assign ov = c >= N; assign o = b[N-1:0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin b <= '0; c <= '0; s <= '0; sc <= '0; end else begin b <= n; c <= k; s <= (s >> (8 * tk)) | ((3*N*8)'(d) << (8 * (sc - (L+2)'(tk)))); sc <= sc - (L+2)'(tk) + (L+2)'(N); end
  assign u = s[N-1:0]; assign f = sc;
endmodule
