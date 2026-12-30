module t8 #(parameter N = 4)(input clk, input [N-1:0][15:0] d, output logic [N-1:0][15:0] q);
 logic [N-1:0][15:0] s; 
 always_comb begin s = d; for (int k = 2; k <= N; k = k * 2) for (int j = k / 2; j > 0; j = j / 2) for (int i = 0; i < N; i++) if ((i & j) == 0 && (i | j) < N) begin automatic int x = i, y = i | j; automatic logic up = (i & k) == 0; if ((s[x] > s[y]) == up) begin automatic logic [15:0] t = s[x]; s[x] = s[y]; s[y] = t; end end end
 always_ff @(posedge clk) q <= s;
endmodule
