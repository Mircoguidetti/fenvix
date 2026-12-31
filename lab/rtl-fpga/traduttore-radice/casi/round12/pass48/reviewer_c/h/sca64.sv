module t #(parameter P = 64, D = 64, N = 64, W = 16) (input logic clk, input logic [P-1:0] v, input logic [P-1:0][$clog2(D)-1:0] r, input logic [P-1:0][$clog2(N)-1:0] c, input logic [P-1:0][W-1:0] d, input logic [$clog2(D)-1:0] ra, output logic [N-1:0][W-1:0] q);
  logic [N-1:0][W-1:0] m [D]; always_ff @(posedge clk) begin for (int i = 0; i < P; i++) if (v[i]) m[r[i]][c[i]] <= d[i]; q <= m[ra]; end
endmodule
