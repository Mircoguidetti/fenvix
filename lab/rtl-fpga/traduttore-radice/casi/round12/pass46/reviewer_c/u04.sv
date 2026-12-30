module u04 #(parameter N = 64, W = 32) (input logic clk, rst_n, input logic [N-1:0] v, input logic [N-1:0][W-1:0] d, input logic [6:0] pop, output logic [N-1:0][W-1:0] q, output logic [7:0] cnt); // gearbox: append of a variable number of words to a buffer, shift out of a variable number
  logic [2*N-1:0][W-1:0] b, n; logic [7:0] c, k; always_comb begin n = b >> (pop * W); k = c - pop; for (int i = 0; i < N; i++) if (v[i] && k < 2 * N) begin n[k] = d[i]; k++; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin b <= '0; c <= '0; end else begin b <= n; c <= k; end assign q = b[N-1:0], cnt = c;
endmodule
