module ap32 #(N=32) (input clk, rst, input [N-1:0][N-1:0] rq, output logic [N-1:0][N-1:0] g);
 localparam W = $clog2(N); logic [N-1:0][W-1:0] gp, ap; logic [N-1:0] mi, mo; logic [N-1:0][N-1:0] gr, acc;
 always_comb begin mi = '0; mo = '0; acc = '0; for (int it=0;it<2;it++) begin gr = '0;
   for (int o=0;o<N;o++) if (!mo[o]) for (int k=0;k<N;k++) begin automatic logic [W-1:0] i = gp[o] + W'(k); if (rq[i][o] && !mi[i]) begin gr[o][i] = 1; break; end end
   for (int i=0;i<N;i++) if (!mi[i]) for (int k=0;k<N;k++) begin automatic logic [W-1:0] o = ap[i] + W'(k); if (gr[o][i]) begin acc[i][o] = 1; mi[i] = 1; mo[o] = 1; break; end end end end
 always_ff @(posedge clk) begin g <= acc; for (int i=0;i<N;i++) if (rst) begin gp[i] <= 0; ap[i] <= 0; end else for (int o=0;o<N;o++) if (acc[i][o]) begin ap[i] <= W'(o + 1); gp[o] <= W'(i + 1); end end
endmodule
