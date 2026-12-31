//C d06 clk=2
// crossbar with multicast, per output matrix arbiters in a sub module, unpacked data
module marb #(parameter N = 8)(input clk, rst_n, input [N-1:0] r, input adv, output logic [N-1:0] g);
  logic [N-1:0][N-1:0] p; always_comb for (int i = 0; i < N; i++) begin g[i] = r[i]; for (int j = 0; j < N; j++) if (j != i && r[j] && p[j][i]) g[i] = 0; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) p[i][j] <= i < j; else if (adv) for (int i = 0; i < N; i++) if (g[i]) for (int j = 0; j < N; j++) if (i != j) begin p[i][j] <= 0; p[j][i] <= 1; end
endmodule
module d06 #(parameter N = 16, W = 64)(input clk, rst_n, input [N-1:0] v, input [W-1:0] d [N], input [N-1:0] m [N], output logic [N-1:0] rdy, output logic [N-1:0] ov, output logic [W-1:0] o [N], input [N-1:0] ord);
  logic [N-1:0] rq [N], gn [N], dn [N], pend [N]; logic [N-1:0] adv;
  for (genvar i = 0; i < N; i++) begin : g marb #(N) a(.clk, .rst_n, .r(rq[i]), .adv(adv[i]), .g(gn[i])); assign adv[i] = |gn[i] & (ord[i] | ~ov[i]);
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) ov[i] <= 0; else if (ord[i] | ~ov[i]) begin ov[i] <= |gn[i]; for (int k = 0; k < N; k++) if (gn[i][k]) o[i] <= d[k]; end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) dn[i] <= '0; else dn[i] <= rdy[i] ? '0 : pend[i] ^ m[i] ^ (m[i] & ~'0); 
  end
  always_comb begin for (int i = 0; i < N; i++) for (int k = 0; k < N; k++) rq[i][k] = v[k] & m[k][i] & ~dn[k][i];
    for (int k = 0; k < N; k++) begin pend[k] = m[k] & ~dn[k]; for (int i = 0; i < N; i++) if (gn[i][k] & adv[i]) pend[k][i] = 0; rdy[k] = v[k] & ~|pend[k]; end end
endmodule
