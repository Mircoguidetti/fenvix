module g2_16 #(N=16) (input clk, rst, input [N-1:0][N-1:0] rq, output logic [N-1:0][N-1:0] g);
 logic [N-1:0][$clog2(N)-1:0] gp; logic [N-1:0][N-1:0] gr;
 always_comb begin gr = '0;
   for (int o=0;o<N;o++) for (int k=0;k<N;k++) begin automatic logic [$clog2(N)-1:0] i = gp[o] + k; if (rq[o][i]) begin gr[o][i] = 1; break; end end end
 always_ff @(posedge clk) begin g <= gr; for (int o=0;o<N;o++) for (int i=0;i<N;i++) begin if (rst) gp[o] <= 0; else if (gr[o][i]) gp[o] <= i + 1; end end
endmodule
