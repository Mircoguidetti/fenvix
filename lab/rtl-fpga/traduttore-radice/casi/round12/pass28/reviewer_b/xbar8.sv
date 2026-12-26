module xbar8(input clk, input [8-1:0][15:0] d, input [8-1:0][2:0] s, input [7:0] v, output logic [8-1:0][15:0] q, output logic [7:0] qv);
logic [7:0][7:0] rq; logic [7:0][2:0] p;
always_comb for (int i = 0; i < 8; i++) for (int j = 0; j < 8; j++) rq[i][j] = v[j] && s[j] == i;
always_ff @(posedge clk) for (int i = 0; i < 8; i++) begin automatic logic f = 0; qv[i] <= 0;
  for (int j = 0; j < 8; j++) begin automatic int k = (j + p[i]) % 8; if (!f && rq[i][k]) begin f = 1; q[i] <= d[k]; qv[i] <= 1; p[i] <= k + 1; end end end
endmodule
