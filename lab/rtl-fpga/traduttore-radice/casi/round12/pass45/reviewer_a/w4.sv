module w4 #(parameter N = 64)(input clk, rst_n, input [N-1:0] rq, output logic [N-1:0] g);
 logic [7:0] p; always_comb begin g = '0; for (int k = 0; k < N; k++) if (!(|g) && rq[(p + k) % N]) g[(p + k) % N] = 1; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= 0; else for (int i = 0; i < N; i++) if (g[i]) p <= (i + 1) % N;
endmodule
