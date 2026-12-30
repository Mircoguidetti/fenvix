// iSLIP-like allocator: requests, grants, accepts, 2 iterations, in one always_comb, unpacked arrays of flags
module alm16 #(N=16) (input clk, rst, input [N-1:0][N-1:0] rq, output logic [N-1:0][N-1:0] g);
 logic [$clog2(N)-1:0] gp [N], ap [N]; logic mi [N], mo [N]; logic gr [N][N]; logic [N-1:0][N-1:0] acc;
 always_comb begin for (int i=0;i<N;i++) begin mi[i] = 0; mo[i] = 0; end acc = '0; for (int it=0;it<2;it++) begin for (int o=0;o<N;o++) for (int i=0;i<N;i++) gr[o][i] = 0;
   for (int o=0;o<N;o++) if (!mo[o]) for (int k=0;k<N;k++) begin automatic int i = int'(4'(gp[o] + k)); if (rq[i][o] && !mi[i]) begin gr[o][i] = 1; break; end end
   for (int i=0;i<N;i++) if (!mi[i]) for (int k=0;k<N;k++) begin automatic int o = int'(4'(ap[i] + k)); if (gr[o][i]) begin acc[i][o] = 1; mi[i] = 1; mo[o] = 1; break; end end end end
 always_ff @(posedge clk) begin g <= acc; for (int i=0;i<N;i++) if (rst) begin gp[i] <= 0; ap[i] <= 0; end else for (int o=0;o<N;o++) if (acc[i][o]) begin ap[i] <= (o + 1) % N; gp[o] <= (i + 1) % N; end end
endmodule
