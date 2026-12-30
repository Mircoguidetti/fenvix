module u5 #(parameter N = 4)(input clk, rst_n, input [N-1:0] rq, input [7:0] u, input uv, output logic [N-1:0] g, output logic [7:0] vic);
 logic [N-1:0] m [N]; 
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) m[i][j] <= i < j; else if (uv) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) if (i != j) if (u == i) m[i][j] <= 0; else if (u == j) m[i][j] <= 1;
 always_comb begin g = '0; vic = 0; for (int i = 0; i < N; i++) begin automatic logic ok = rq[i]; for (int j = 0; j < N; j++) if (j != i && rq[j] && !m[i][j]) ok = 0; g[i] = ok; if (ok) vic = i; end end
endmodule
