module g3 #(parameter N = 64, W = 16)(input clk, input [N-1:0] v, input [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, output logic [6:0] cnt);
 always_ff @(posedge clk) begin automatic int k = 0; q <= '0; for (int i = 0; i < N; i++) if (v[i]) begin q[k] <= d[i]; k++; end cnt <= k; end
endmodule
