// butterfly compactor, Benes router, bitonic sorter, wallace-ish tree, top-k: combinational networks as an AI team writes them
module comp #(parameter int N = 16, W = 8) (input logic [N-1:0] v, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, output logic [$clog2(N):0] n);
  localparam int S = $clog2(N);
  logic [S:0][N-1:0][W-1:0] st; logic [S:0][N-1:0][S:0] mv; logic [S:0][N-1:0] vl;
  always_comb begin logic [S:0] z; z = '0; st = '0; mv = '0; vl = '0;
    for (int i = 0; i < N; i++) begin st[0][i] = v[i] ? d[i] : '0; mv[0][i] = v[i] ? z : '0; vl[0][i] = v[i]; if (!v[i]) z = z + 1'b1; end
    for (int s = 0; s < S; s++) for (int i = 0; i < N; i++) if (vl[s][i]) begin
       if (mv[s][i][s] && i >= (1 << s)) begin st[s+1][i-(1<<s)] = st[s][i]; mv[s+1][i-(1<<s)] = mv[s][i]; vl[s+1][i-(1<<s)] = 1'b1; end
       else begin st[s+1][i] = st[s][i]; mv[s+1][i] = mv[s][i]; vl[s+1][i] = 1'b1; end end
    q = st[S]; n = (S+1)'(N) - z; end
endmodule
module bitonic #(parameter int N = 8, W = 8) (input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
  function automatic logic [N-1:0][W-1:0] srt(logic [N-1:0][W-1:0] x); logic [W-1:0] t; srt = x;
    for (int k = 2; k <= N; k = k << 1) for (int j = k >> 1; j > 0; j = j >> 1) for (int i = 0; i < N; i++) if ((i & j) == 0 && (i ^ j) < N) begin
        if (((i & k) == 0) == (srt[i] > srt[i ^ j])) begin t = srt[i]; srt[i] = srt[i ^ j]; srt[i ^ j] = t; end end
    return srt; endfunction
  assign q = srt(d);
endmodule
module d1 #(parameter int N = 16, W = 8) (input logic clk, input logic [N-1:0] v, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, s, output logic [$clog2(N):0] n);
  logic [N-1:0][W-1:0] a, b, dq; logic [N-1:0] vq; logic [$clog2(N):0] c; always_ff @(posedge clk) begin dq <= d; vq <= v; end
  comp #(N, W) u (.v(vq), .d(dq), .q(a), .n(c)); bitonic #(N, W) b0 (.d(dq), .q(b)); always_ff @(posedge clk) begin q <= a; n <= c; s <= b; end
endmodule
