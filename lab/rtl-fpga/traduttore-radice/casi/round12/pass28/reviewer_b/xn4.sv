module xn4(input clk, input [1:0][3:0] v, input [3:0][63:0] d, output logic [1:0][63:0] q);
logic [1:0][1:0] p;
always_ff @(posedge clk) for (int i = 0; i < 2; i++) begin automatic logic f = 0; for (int j = 0; j < 4; j++) begin automatic int k = (j + p[i]) % 4; if (!f && v[i][k]) begin f = 1; q[i] <= d[k]; p[i] <= k + 1; end end end
endmodule
