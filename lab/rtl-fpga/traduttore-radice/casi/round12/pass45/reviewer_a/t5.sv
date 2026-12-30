module t5 #(parameter N = 64)(input clk, input [N-1:0][7:0] d, input [N/2-1:0] c, output logic [N-1:0][7:0] q);
 localparam L = $clog2(N); logic [N-1:0][7:0] s [L+1];
 always_comb begin s[0] = d; for (int l = 0; l < L; l++) begin s[l+1] = s[l]; for (int i = 0; i < N; i++) if (!i[l]) begin if (c[i/2] ^ s[l][i][0]) begin s[l+1][i] = s[l][i | (1 << l)]; s[l+1][i | (1 << l)] = s[l][i]; end end end end
 always_ff @(posedge clk) q <= s[L];
endmodule
