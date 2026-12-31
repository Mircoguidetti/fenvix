// an omega / butterfly network with a valid bit: each packet goes to one of the two outputs of its switch
module t #(parameter N = 128, W = 16, S = $clog2(N)) (input logic clk, input logic [N-1:0] v, input logic [N-1:0][S-1:0] tg, input logic [N-1:0][W-1:0] d, output logic [N-1:0] ov, output logic [N-1:0][W-1:0] q);
  typedef struct packed { logic v; logic [S-1:0] t; logic [W-1:0] d; } p_t;
  p_t [N-1:0] st [S+1];
  always_comb begin
    for (int i = 0; i < N; i++) st[0][i] = '{v[i], tg[i], d[i]};
    for (int s = 0; s < S; s++) begin
      st[s+1] = '0;
      for (int k = 0; k < N/2; k++) begin
        if (st[s][k].v)       st[s+1][2*k + 32'(st[s][k].t[S-1-s])] = st[s][k];
        if (st[s][k + N/2].v) st[s+1][2*k + 32'(st[s][k + N/2].t[S-1-s])] = st[s][k + N/2];
      end
    end
  end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin ov[i] <= st[S][i].v; q[i] <= st[S][i].d; end
endmodule
