//T t
// scratchpad with 8 lanes and 8 banks: conflicts, scatter of address and data, gather of the answer
module t(input clk, rst, input [8-1:0] v, wr, input [8-1:0][11:0] a, input [8-1:0][31:0] d, output logic [8-1:0] g, output logic [8-1:0][31:0] q, output logic [8-1:0] qv);
 localparam N = 8, B = $clog2(N); logic [N-1:0] bv, bw; logic [N-1:0][11-B:0] ba; logic [N-1:0][31:0] bd, bq; logic [N-1:0][B-1:0] src;
 always_comb begin g = '0; bv = '0; bw = '0; ba = '0; bd = '0; for (int i = 0; i < N; i++) if (v[i] && !bv[a[i][B-1:0]]) begin bv[a[i][B-1:0]] = 1'b1; g[i] = 1'b1; bw[a[i][B-1:0]] = wr[i]; ba[a[i][B-1:0]] = a[i][11:B]; bd[a[i][B-1:0]] = d[i]; end end
 for (genvar k = 0; k < N; k++) begin : bk logic [31:0] m [1 << (12 - B)]; always_ff @(posedge clk) if (bv[k]) begin if (bw[k]) m[ba[k]] <= bd[k]; else bq[k] <= m[ba[k]]; end end
 always_ff @(posedge clk) for (int i = 0; i < N; i++) begin src[i] <= a[i][B-1:0]; qv[i] <= g[i] & ~wr[i] & ~rst; end always_comb for (int i = 0; i < N; i++) q[i] = bq[src[i]]; endmodule
