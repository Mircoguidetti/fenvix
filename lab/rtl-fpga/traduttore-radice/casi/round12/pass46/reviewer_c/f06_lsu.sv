// tensor load/store with banks of memories, conflict resolution, 16 lanes to 16 banks, registered outputs, hash of the bank
module ram1rw #(parameter A = 8, W = 32) (input logic clk, me, we, input logic [A-1:0] a, input logic [W/8-1:0] bw, input logic [W-1:0] d, output logic [W-1:0] q);
  logic [W-1:0] m [2**A]; logic [W-1:0] mask; for (genvar i = 0; i < W/8; i++) assign mask[8*i+7 -: 8] = {8{bw[i]}};
  always_ff @(posedge clk) if (me) if (we) m[a] <= (d & mask) | (m[a] & ~mask); else q <= m[a];
endmodule
module f06 #(parameter N = 8, A = 6) (input logic clk, rst_n, v, we, output logic rdy, input logic [N-1:0] act, input logic [N-1:0][$clog2(N)+A+1:0] ad, input logic [N-1:0][31:0] wd, input logic [N-1:0][3:0] be, output logic rv, output logic [N-1:0][31:0] rd);
  localparam B = $clog2(N); logic [N-1:0] pend, done, gnt, cur; logic [N-1:0][B-1:0] bk; logic [N-1:0][B-1:0] src; logic [N-1:0] use_; logic [31:0] q [N]; logic [N-1:0] gq; logic [N-1:0][B-1:0] bq; logic [N-1:0][31:0] hold; logic busy, fin, finq;
  assign cur = busy ? pend : act & {N{v}};
  always_comb begin use_ = '0; src = '0; gnt = '0; for (int i = 0; i < N; i++) begin bk[i] = ad[i][2 +: B] ^ ad[i][2+B +: B]; end
    for (int i = 0; i < N; i++) if (cur[i] && !use_[bk[i]]) begin use_[bk[i]] = 1'b1; src[bk[i]] = B'(i); gnt[i] = 1'b1; end end
  assign done = cur & ~gnt, fin = |cur & ~|done, rdy = ~|done;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin pend <= '0; busy <= 0; gq <= 0; finq <= 0; rv <= 0; end else begin pend <= done; busy <= |done; gq <= gnt & {N{~we}}; finq <= fin & ~we; rv <= finq; end
  always_ff @(posedge clk) begin bq <= bk; for (int i = 0; i < N; i++) if (gq[i]) hold[i] <= q[bq[i]]; end
  assign rd = hold;
  for (genvar b = 0; b < N; b++) begin : gb ram1rw #(A) r (.clk, .me(use_[b]), .we, .a(ad[src[b]][2+B +: A]), .bw(be[src[b]]), .d(wd[src[b]]), .q(q[b])); end
endmodule
