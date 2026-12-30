module arb #(parameter N = 32)(input clk, rst_n, input [N-1:0] rq, output logic [N-1:0] g); logic [7:0] p; always_comb begin g = '0; for (int k = 0; k < N; k++) if (!(|g) && rq[(p + k) % N]) g[(p + k) % N] = 1; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= 0; else for (int i = 0; i < N; i++) if (g[i]) p <= (i + 1) % N; endmodule
module w6 #(parameter N = 32)(input clk, rst_n, input [N-1:0][N-1:0] rq, output [N-1:0][N-1:0] g);
 for (genvar o = 0; o < N; o++) begin : a logic [N-1:0] c; for (genvar i = 0; i < N; i++) assign c[i] = rq[i][o]; arb #(N) u(.clk, .rst_n, .rq(c), .g(g[o])); end
endmodule
