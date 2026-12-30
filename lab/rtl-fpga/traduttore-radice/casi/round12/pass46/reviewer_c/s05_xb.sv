module s05 #(parameter N = 64, W = 512) (input logic clk, input logic [N-1:0] v, input logic [N-1:0][W-1:0] d, input logic [N-1:0][$clog2(N)-1:0] to, output logic [N-1:0] ov, output logic [N-1:0][W-1:0] q);
  logic [N-1:0] nv; logic [N-1:0][W-1:0] n; always_comb begin nv = '0; n = '0; for (int i = 0; i < N; i++) if (v[i] && !nv[to[i]]) begin nv[to[i]] = 1; n[to[i]] = d[i]; end end
  always_ff @(posedge clk) begin ov <= nv; for (int o = 0; o < N; o++) if (nv[o]) q[o] <= n[o]; end
endmodule
