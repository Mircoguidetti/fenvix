module xbar(input clk, input [3:0][7:0] d, input [3:0][3:0] rq, output logic [3:0][7:0] q, output logic [3:0] qv);
logic [3:0][1:0] p;
always_ff @(posedge clk) for (int i = 0; i < 4; i++) begin automatic logic f = 0; qv[i] <= 0;
  for (int j = 0; j < 4; j++) begin automatic int k = (j + p[i]) % 4; if (!f && rq[i][k]) begin f = 1; q[i] <= d[k]; qv[i] <= 1; p[i] <= k + 1; end end end
endmodule
