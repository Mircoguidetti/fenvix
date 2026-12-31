module t #(N=4, W=8)(input logic clk, rst_n, input logic [N-1:0] iv, output logic [N-1:0] ir, input logic [N-1:0][W-1:0] id, output logic ov, input logic or_, output logic [W-1:0] od, output logic [1:0] os); // matrix arbiter with skid buffer
 logic [N-1:0][N-1:0] p; logic [N-1:0] g; logic sv; logic [W-1:0] sd; logic [1:0] ss, s; logic [W-1:0] d; logic v, r;
 always_comb begin g = iv; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) if (i != j && iv[j] && p[j][i]) g[i] = 0; v = |g; s = 0; d = '0; for (int i = 0; i < N; i++) if (g[i]) begin s |= 2'(i); d |= id[i]; end end
 assign r = !sv, ir = g & {N{r}};
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) p[i][j] <= i < j; ov <= 0; sv <= 0; end else begin if (v & r) for (int i = 0; i < N; i++) if (g[i]) begin p[i] <= '0; for (int j = 0; j < N; j++) if (i != j) p[j][i] <= 1; end
  if (or_ | !ov) begin ov <= sv | v; od <= sv ? sd : d; os <= sv ? ss : s; sv <= 0; end else if (v & r) begin sv <= 1; sd <= d; ss <= s; end end
endmodule
