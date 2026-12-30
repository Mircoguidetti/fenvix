// islip 32 x 32, two rounds, grants and accepts in plain arrays of bits, pointers in arrays, the choice of each one in a function that gets a packed row
module t11 #(parameter N = 32) (input logic clk, rst, input logic [N-1:0][N-1:0] rq, output logic [N-1:0][N-1:0] mt); localparam L = $clog2(N); logic [L-1:0] gp [N], ap [N], gn [N], an [N];
  function automatic logic [L:0] rr(input logic [N-1:0] r, input logic [L-1:0] p); rr = '0; for (int k = N - 1; k >= 0; k--) if (r[(int'(p) + k) % N]) rr = {1'b1, L'((int'(p) + k) % N)}; endfunction
  always_comb begin logic g [N][N]; logic [N-1:0] ib, ob; logic [L:0] x; mt = '0; ib = '0; ob = '0; gn = gp; an = ap;
    for (int it = 0; it < 2; it++) begin
      for (int o = 0; o < N; o++) begin logic [N-1:0] c; for (int i = 0; i < N; i++) begin g[i][o] = 0; c[i] = rq[i][o] & ~ib[i] & ~ob[o]; end x = rr(c, gp[o]); if (x[L]) g[x[L-1:0]][o] = 1; end
      for (int i = 0; i < N; i++) begin logic [N-1:0] c; for (int o = 0; o < N; o++) c[o] = g[i][o]; x = rr(c, ap[i]); if (x[L]) begin mt[i][x[L-1:0]] = 1; ib[i] = 1; ob[x[L-1:0]] = 1; if (it == 0) begin an[i] = x[L-1:0] + 1'b1; gn[x[L-1:0]] = L'(i + 1); end end end end end
  always_ff @(posedge clk) if (rst) begin gp <= '{default: '0}; ap <= '{default: '0}; end else begin gp <= gn; ap <= an; end
endmodule
