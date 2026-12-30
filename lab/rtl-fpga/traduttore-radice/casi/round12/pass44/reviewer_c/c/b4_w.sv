// sparse decoder: bitmap + compressed values -> dense, prefix popcount, compactor, run length, CSR walker
module b4 #(parameter int N = 16, parameter int DW = 8, localparam type val_t = logic [DW-1:0], localparam type vec_t = val_t [N-1:0]) (
  input logic clk, input logic rst, input logic [N-1:0] bm, input vec_t cv, input logic iv, output vec_t dn, output logic [N-1:0] nz, output vec_t cp, output logic [$clog2(N+1)-1:0] cnt, output logic ov,
  input logic [7:0] rptr [5], output logic [7:0] col_a, output logic [2:0] row, output logic rv, input logic rr, output logic done);
  typedef logic [$clog2(N+1)-1:0] c_t;
  c_t [N:0] pfx;
  always_comb begin pfx[0] = '0; for (int i = 0; i < N; i++) pfx[i+1] = pfx[i] + c_t'(bm[i]); end
  vec_t d_c; always_comb for (int i = 0; i < N; i++) d_c[i] = bm[i] ? cv[pfx[i][$clog2(N)-1:0]] : '0;
  vec_t st [$clog2(N)+1]; c_t [N-1:0] mv [$clog2(N)+1];
  logic [N-1:0] nzc; always_comb foreach (nzc[i]) nzc[i] = |cv[i];
  always_comb begin automatic c_t z = '0; foreach (st[s]) begin st[s] = '0; mv[s] = '0; end
    for (int i = 0; i < N; i++) begin st[0][i] = nzc[i] ? cv[i] : '0; mv[0][i] = nzc[i] ? z : '0; if (!nzc[i]) z++; end
    for (int s = 0; s < $clog2(N); s++) for (int i = 0; i < N; i++) begin
      if (mv[s][i][s]) begin st[s+1][i - (1 << s)] |= st[s][i]; mv[s+1][i - (1 << s)] |= mv[s][i]; end
      else begin st[s+1][i] |= st[s][i]; mv[s+1][i] |= mv[s][i]; end end end
  always_ff @(posedge clk) begin if (rst) ov <= 0; else ov <= iv; if (iv) begin dn <= d_c; nz <= nzc; cp <= st[$clog2(N)]; cnt <= pfx[N]; end end
  logic [7:0] k; logic run;
  assign rv = run && k < rptr[row+1]; assign col_a = k; 
  always_ff @(posedge clk) if (rst) begin row <= 0; k <= 0; run <= 0; done <= 0; end
    else begin done <= 0; if (iv && !run) begin run <= 1; row <= 0; k <= rptr[0]; end
      else if (run) begin if (rv) begin if (rr) k <= k + 1; end else if (row == 3) begin run <= 0; done <= 1; end else begin row <= row + 1; k <= rptr[row+1]; end end end
endmodule
