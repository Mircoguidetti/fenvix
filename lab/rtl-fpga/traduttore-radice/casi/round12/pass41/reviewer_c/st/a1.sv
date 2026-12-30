module a1(input clk, input [3:0] v, input [3:0][1:0] t, input [3:0][7:0] d, output logic [3:0][7:0] q, output logic [3:0] ov);
always_ff @(posedge clk) begin ov <= '0; for (int i = 3; i >= 0; i--) if (v[i]) begin q[t[i]] <= d[i]; ov[t[i]] <= 1'b1; end end endmodule
