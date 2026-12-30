module n2 #(parameter int N = 16, W = 16) (input logic [N-1:0][W-1:0] d, input logic [3:0] sh, output logic [N-1:0][W-1:0] q);
  logic [N-1:0][W-1:0] st [5];
  always_comb begin st[0] = d; for (int s = 0; s < 4; s++) begin st[s+1] = '0; for (int i = 0; i < N; i++) if (sh[s]) begin if (i >= (1<<s)) st[s+1][i-(1<<s)] = st[s][i]; end else st[s+1][i] = st[s][i]; end q = st[4]; end
endmodule
