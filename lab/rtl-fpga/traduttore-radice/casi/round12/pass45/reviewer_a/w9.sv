// the same two-step matching written with one arbiter for each port, in instances
module arb #(parameter N = 16)(input [N-1:0] rq, input [7:0] p, output logic [N-1:0] g); always_comb begin g = '0; for (int k = 0; k < N; k++) if (!(|g) && rq[(p + k) % N]) g[(p + k) % N] = 1; end endmodule
module w9 #(parameter N = 16)(input clk, rst_n, input [N-1:0][N-1:0] rq, output logic [N-1:0][N-1:0] v);
 logic [N-1:0][7:0] gp, ap; wire [N-1:0][N-1:0] g, a; logic [N-1:0][N-1:0] rt, gt; always_comb for (int i = 0; i < N; i++) for (int o = 0; o < N; o++) begin rt[o][i] = rq[i][o]; gt[i][o] = g[o][i]; end
 for (genvar i = 0; i < N; i++) begin : u arb #(N) x(.rq(rt[i]), .p(gp[i]), .g(g[i])); arb #(N) y(.rq(gt[i]), .p(ap[i]), .g(a[i])); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin gp <= '0; ap <= '0; v <= '0; end else begin v <= a; for (int i = 0; i < N; i++) for (int o = 0; o < N; o++) if (a[i][o]) begin gp[o] <= (i + 1) % N; ap[i] <= (o + 1) % N; end end
endmodule
