module xn2(input clk, input [3:0] v, input [3:0][15:0] d, output logic [15:0] q);
logic [1:0] p;
always_ff @(posedge clk) begin automatic logic f = 0; for (int j = 0; j < 4; j++) begin automatic int k = (j + p) % 4; if (!f && v[k]) begin f = 1; q <= d[k]; p <= k + 1; end end end
endmodule
