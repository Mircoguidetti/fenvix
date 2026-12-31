// round robin arbiter: double-mask, lock, last grant; matrix arbiter; weighted
module arb1 #(parameter N=6)(input clk, rst, input [N-1:0] req, input lock, input [N-1:0][2:0] wt, output reg [N-1:0] gnt, output reg [$clog2(N)-1:0] idx, output [N-1:0] mgnt, output reg [N-1:0] wg);
  reg [N-1:0] mask; wire [N-1:0] mr = req & mask; wire [N-1:0] g1 = mr & (~mr + 1'b1), g2 = req & -req; wire [N-1:0] g = |mr ? g1 : g2;
  always @(posedge clk or posedge rst)
    if (rst) begin mask <= {N{1'b1}}; gnt <= 0; end
    else if (!(lock && |(gnt & req))) begin gnt <= g; if (|g) mask <= ~((g - 1) | g); end
  always @* begin : enc integer k; idx = 0; for (k = 0; k < N; k = k + 1) if (gnt[k]) idx = idx | k[$clog2(N)-1:0]; end
  // matrix
  reg [N-1:0] m [0:N-1]; genvar i, j;
  generate for (i = 0; i < N; i = i + 1) begin : R
    wire [N-1:0] blk;
    for (j = 0; j < N; j = j + 1) begin : C
      if (i == j) begin assign blk[j] = 1'b0; always @(posedge clk) m[i][j] <= 1'b0; end
      else begin assign blk[j] = req[j] & m[j][i];
        always @(posedge clk or posedge rst) if (rst) m[i][j] <= (i < j); else if (mgnt[i]) m[i][j] <= 1'b0; else if (mgnt[j]) m[i][j] <= 1'b1; end
    end
    assign mgnt[i] = req[i] & ~|blk;
  end endgenerate
  // weighted deficit
  reg [3:0] cr [N]; reg [2:0] cur; reg found;
  always @(posedge clk) if (rst) begin cur <= 0; wg <= 0; for (int q = 0; q < N; q++) cr[q] <= 0; end
    else begin found = 0; wg <= 0;
      for (int q = 0; q < N; q++) begin automatic int s = cur + q; if (s >= N) s -= N;
        if (!found && req[s] && cr[s] != 0) begin found = 1; wg[s] <= 1; cr[s] <= cr[s] - 1; cur <= s[2:0]; end end
      if (!found) begin for (int q = 0; q < N; q++) cr[q] <= {1'b0, wt[q]} + 1; cur <= cur == N-1 ? 0 : cur + 1; end end
endmodule
