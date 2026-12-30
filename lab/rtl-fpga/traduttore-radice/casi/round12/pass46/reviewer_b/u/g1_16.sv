module g1_16 #(N=16) (input clk, rst, input [N-1:0][N-1:0] rq, output logic [N-1:0][N-1:0] g);
 logic [$clog2(N)-1:0] gp [N]; logic gr [N][N];
 always_comb begin for (int o=0;o<N;o++) for (int i=0;i<N;i++) gr[o][i] = 0;
   for (int o=0;o<N;o++) for (int k=0;k<N;k++) begin automatic int i = (gp[o] + k) % N; if (rq[i][o]) begin gr[o][i] = 1; break; end end end
 always_ff @(posedge clk) begin for (int o=0;o<N;o++) for (int i=0;i<N;i++) begin g[o][i] <= gr[o][i]; if (rst) gp[o] <= 0; else if (gr[o][i]) gp[o] <= (i + 1) % N; end end
endmodule
