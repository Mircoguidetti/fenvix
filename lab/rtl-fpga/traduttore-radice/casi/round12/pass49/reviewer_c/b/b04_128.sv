//C b04 clk=2
// Benes-like permutation, barrel rotate, and expand/compress for sparse lanes
module b04 #(parameter int N = 128, W = 8, L = $clog2(N))(input logic clk, input logic [N-1:0][W-1:0] d, input logic [N-1:0] nz, input logic [2*L-2:0][N/2-1:0] sw, input logic [L-1:0] rot, output logic [N-1:0][W-1:0] rq, bq, cq, xq, output logic [L:0] cnt);
  function automatic logic [L-1:0] rol(input logic [L-1:0] x); return {x[L-2:0], x[L-1]}; endfunction
  logic [W-1:0] st [2*L][N]; logic [N-1:0][W-1:0] rs [L+1]; logic [L:0] pc [N+1]; logic [N-1:0][W-1:0] cp, ex; logic [L:0] k;
  always_comb begin
    for (int i = 0; i < N; i++) st[0][i] = d[i];
    for (int s = 0; s < 2*L-1; s++) for (int i = 0; i < N/2; i++) begin
      automatic logic [L-1:0] u = L'(2*i), w = L'(2*i+1);
      st[s+1][rol(u)] = sw[s][i] ? st[s][w] : st[s][u];
      st[s+1][rol(w)] = sw[s][i] ? st[s][u] : st[s][w];
    end
  end
  always_comb begin rs[0] = d; for (int s = 0; s < L; s++) for (int i = 0; i < N; i++) rs[s+1][i] = rot[s] ? rs[s][(i + (1 << s)) % N] : rs[s][i]; end
  always_comb begin pc[0] = '0; for (int i = 0; i < N; i++) pc[i+1] = pc[i] + (L+1)'(nz[i]); cp = '0; for (int i = 0; i < N; i++) if (nz[i]) cp[pc[i][L-1:0]] = d[i]; end
  always_comb begin k = '0; ex = '0; for (int i = 0; i < N; i++) if (nz[i]) begin ex[i] = d[k[L-1:0]]; k++; end end
  always_ff @(posedge clk) begin rq <= rs[L]; for (int i = 0; i < N; i++) bq[i] <= st[2*L-1][i]; cq <= cp; xq <= ex; cnt <= pc[N]; end
endmodule
