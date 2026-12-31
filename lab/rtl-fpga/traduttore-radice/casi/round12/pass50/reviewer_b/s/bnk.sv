// interleaved scratch pad: N ports, N banks, conflicts
module bnk #(parameter N=SIZE, A=6, W=32, B=$clog2(N))(input logic clk, rst_n, input logic [N-1:0] rq, we, input logic [N-1:0][A+B-1:0] ad, input logic [N-1:0][W-1:0] wd, input logic [N-1:0][W/8-1:0] be, output logic [N-1:0] gn, rv, output logic [N-1:0][W-1:0] rd);
  logic [N-1:0][N-1:0] hit, win; logic [N-1:0][B-1:0] own, ownq, bq; logic [N-1:0] act; logic [N-1:0][W-1:0] q; logic [B-1:0] rr;
  for (genvar b = 0; b < N; b++) begin : bk
    logic [W-1:0] mem [1<<A]; always_comb begin for (int p = 0; p < N; p++) hit[b][p] = rq[p] && ad[p][B-1:0] == b; win[b] = '0; own[b] = '0; for (int i = N-1; i >= 0; i--) if (hit[b][B'(rr + i)]) begin own[b] = B'(rr + i); end if (|hit[b]) win[b][own[b]] = 1; act[b] = |hit[b]; end
    always_ff @(posedge clk) if (act[b]) begin if (we[own[b]]) begin for (int y = 0; y < W/8; y++) if (be[own[b]][y]) mem[ad[own[b]][A+B-1:B]][8*y +: 8] <= wd[own[b]][8*y +: 8]; end else q[b] <= mem[ad[own[b]][A+B-1:B]]; end
  end
  always_comb for (int p = 0; p < N; p++) begin gn[p] = 0; for (int b = 0; b < N; b++) gn[p] |= win[b][p]; rd[p] = q[bq[p]]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rr <= '0; rv <= '0; bq <= '0; end else begin rr <= rr + 1'b1; rv <= gn & ~we; for (int p = 0; p < N; p++) bq[p] <= ad[p][B-1:0]; end
endmodule
