module t(input clk, input [5:0][15:0] d, output logic [5:0][15:0] q);
logic [15:0] s [6];
always_comb begin for (int i = 0; i < 6; i++) s[i] = d[i]; for (int r = 0; r < 6; r++) for (int i = r & 1; i + 1 < 6; i += 2) if (s[i] > s[i + 1]) begin automatic logic [15:0] x = s[i]; s[i] = s[i + 1]; s[i + 1] = x; end end
always_ff @(posedge clk) for (int i = 0; i < 6; i++) q[i] <= s[i];
endmodule
