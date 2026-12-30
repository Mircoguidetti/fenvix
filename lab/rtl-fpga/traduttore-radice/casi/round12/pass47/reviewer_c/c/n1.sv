module n1 #(parameter int N = 16, W = 16) (input logic [N-1:0][W-1:0] d, input logic [3:0] sh, output logic [N-1:0][W-1:0] q);
  logic [N-1:0][W-1:0] st [5];
  always_comb begin st[0] = d; for (int s = 0; s < 4; s++) for (int i = 0; i < N; i++) st[s+1][i] = sh[s] ? st[s][(i + (1 << s)) % N] : st[s][i]; q = st[4]; end
endmodule
