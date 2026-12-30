module t(input clk, input [7:0][15:0] d, output logic [7:0][15:0] q);
typedef logic [15:0] a_t [8];
always_ff @(posedge clk) begin a_t s; for (int i = 0; i < 8; i++) s[i] = d[i];
 for (int p = 2; p <= 8; p = p * 2) for (int h = p / 2; h > 0; h = h / 2) for (int i = 0; i < 8; i++) if ((i & h) == 0) begin automatic logic up = (i & p) == 0; if ((s[i] > s[i + h]) == up) begin automatic logic [15:0] x = s[i]; s[i] = s[i + h]; s[i + h] = x; end end
 for (int i = 0; i < 8; i++) q[i] <= s[i]; end
endmodule
