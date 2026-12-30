module g2 #(parameter N = 32, B = 32)(input clk, rst, input [N-1:0] v, input [N-1:0][4:0] ix, output logic [B-1:0][15:0] c);
 logic [B-1:0][15:0] n; always_comb begin n = c; for (int i = 0; i < N; i++) if (v[i]) n[ix[i]] = n[ix[i]] + 1; end always_ff @(posedge clk) if (rst) c <= '0; else c <= n;
endmodule
