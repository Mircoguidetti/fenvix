// odd-even merge / compare-exchange pipeline with keys: swap by writing places i ^ s
module t #(parameter N = 256, W = 16, S = 8) (input logic clk, input logic en, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
  logic [N-1:0][W-1:0] st [S+1];
  always_ff @(posedge clk) if (en) begin st[0] <= d; for (int s = 0; s < S; s++) for (int i = s % 2; i + 1 < N; i += 2) begin automatic logic sw; sw = st[s][i] > st[s][i+1]; st[s+1][i + 32'(sw)] <= st[s][i]; st[s+1][i + 32'(!sw)] <= st[s][i+1]; end end
  assign q = st[S];
endmodule
