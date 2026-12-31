// sparse: prefix sum, then lanes moved to their place in log stages by packed two-dimensional arrays
module spa #(parameter N=SIZE, L=$clog2(N))(input logic clk, input logic [N-1:0] m, input logic [N-1:0][15:0] d, output logic [N-1:0][15:0] q, output logic [L:0] n);
  logic [N-1:0][L:0] ps; always_comb begin ps[0] = '0; for (int i = 1; i < N; i++) ps[i] = ps[i-1] + {{L{1'b0}}, ~m[i-1]}; end
  logic [N-1:0][15:0] x [L+1]; logic [N-1:0][L:0] s [L+1]; logic [N-1:0] vv [L+1];
  always_comb begin x[0] = d; s[0] = ps; vv[0] = m;
    for (int l = 0; l < L; l++) begin x[l+1] = '0; s[l+1] = '0; vv[l+1] = '0; for (int i = 0; i < N; i++) if (vv[l][i]) begin automatic int t = s[l][i][l] ? i - (1 << l) : i; if (t >= 0) begin x[l+1][t] = x[l][i]; s[l+1][t] = s[l][i]; vv[l+1][t] = 1'b1; end end end end
  always_ff @(posedge clk) begin q <= x[L]; n <= $countones(m); end
endmodule
