// select network of an attention unit: each of log2(N) stages takes lane i or lane i^(1<<s), chosen by a bit of the lane's own control (Benes-like), stages kept as an array of buses
module g5 #(parameter int N = 32, parameter int W = 16) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [$clog2(N)-1:0][N-1:0] c, output logic [N-1:0][W-1:0] q);
  localparam int S = $clog2(N); logic [N-1:0][W-1:0] st [S+1];
  always_comb begin st[0] = d; for (int s = 0; s < S; s++) for (int i = 0; i < N; i++) if (c[s][i]) st[s+1][i] = st[s][i ^ (1 << s)]; else st[s+1][i] = st[s][i]; end
  always_ff @(posedge clk) q <= st[S];
endmodule
