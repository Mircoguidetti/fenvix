module z01d #(parameter N = 64, IT = 1) (input logic clk, rst_n, input logic [N-1:0][N-1:0] voq, output logic [N-1:0][N-1:0] gr, output logic [N-1:0] mi, mo);
  localparam L = $clog2(N); logic [L-1:0] gp [N], ap [N], gpn [N], apn [N];
  function automatic logic [N-1:0] rr(input logic [N-1:0] r, input logic [L-1:0] p); rr = '0; for (int k = 0; k < N; k++) begin automatic logic [L-1:0] j = p + L'(k); if (r[j]) begin rr[j] = 1'b1; return rr; end end endfunction
  always_comb begin logic [N-1:0] g [N], a [N], c;
    gr = '0; mi = '0; mo = '0; gpn = gp; apn = ap;
    for (int t = 0; t < IT; t++) begin
      for (int o = 0; o < N; o++) begin for (int i = 0; i < N; i++) c[i] = voq[i][o] & ~mi[i] & ~mo[o]; g[o] = rr(c, gp[o]); end
      for (int i = 0; i < N; i++) begin for (int o = 0; o < N; o++) c[o] = g[o][i]; a[i] = rr(c, ap[i]); end
      for (int i = 0; i < N; i++) for (int o = 0; o < N; o++) if (a[i][o]) begin gr[i][o] = 1; mi[i] = 1; mo[o] = 1; if (t == 0) begin gpn[o] = L'(i + 1); apn[i] = L'(o + 1); end end
    end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin gp <= '{default: '0}; ap <= '{default: '0}; end else begin gp <= gpn; ap <= apn; end
endmodule
