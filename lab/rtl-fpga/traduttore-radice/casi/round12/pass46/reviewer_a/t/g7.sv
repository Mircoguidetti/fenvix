module g7 #(parameter N = 128, K = 8)(input clk, rst_n, input [K-1:0] al, input [K-1:0] fr, input [K-1:0][6:0] fi, output logic [K-1:0] ok, output logic [K-1:0][6:0] id); // free list
 logic [N-1:0] u, t; always_comb begin t = u; ok = '0; id = '0; for (int k = 0; k < K; k++) if (al[k]) for (int i = 0; i < N; i++) if (!t[i]) begin ok[k] = 1; id[k] = i; t[i] = 1; break; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) u <= '0; else begin u <= t; for (int k = 0; k < K; k++) if (fr[k]) u[fi[k]] <= 0; end
endmodule
