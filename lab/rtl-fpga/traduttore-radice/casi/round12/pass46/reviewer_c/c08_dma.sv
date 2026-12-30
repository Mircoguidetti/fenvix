// DMA: descriptors, 3 nested strides, unaligned copy with a shifter, write strobes
package dma; typedef struct packed { logic [39:0] src, dst; logic [15:0] len; logic [15:0] n1, n2; logic signed [23:0] ss1, ds1, ss2, ds2; logic irq; logic [2:0] rsv; } desc_t;
  typedef enum logic [2:0] {IDLE, FETCH, CALC, RD, WR, NEXT, DONE} st_e; endpackage
module c08 import dma::*; #(parameter B = 64) (input logic clk, rst_n, push, input desc_t din, output logic full, output logic ar_v, input logic ar_r, output logic [39:0] ar_a, output logic [7:0] ar_len, input logic r_v, output logic r_r, input logic [B*8-1:0] r_d, input logic r_last,
   output logic aw_v, input logic aw_r, output logic [39:0] aw_a, output logic w_v, input logic w_r, output logic [B*8-1:0] w_d, output logic [B-1:0] w_s, output logic irq, output logic [31:0] bytes);
  localparam L = $clog2(B);
  desc_t q [4], d; logic [2:0] wp, rp; st_e st, nx; logic [15:0] i1, i2, left; logic signed [39:0] s0, d0, s1, d1; logic [B*8-1:0] hold; logic [L-1:0] so, dd; logic [2*B*8-1:0] sh; logic [L:0] now; logic w_done;
  assign full = wp - rp == 3'd4, so = s1[L-1:0], dd = d1[L-1:0];
  always_ff @(posedge clk) if (push && !full) q[wp[1:0]] <= din;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {wp, rp} <= '0; else begin wp <= wp + 3'(push & !full); rp <= rp + 3'(st == FETCH); end
  always_comb begin nx = st; unique0 case (st) IDLE: if (wp != rp) nx = FETCH; FETCH: nx = CALC; CALC: nx = left == 0 ? NEXT : RD; RD: if (r_v && r_r && r_last) nx = WR; WR: if (w_done) nx = left > 16'(now) ? CALC : NEXT;
    NEXT: nx = i1 + 1 < d.n1 || i2 + 1 < d.n2 ? CALC : DONE; DONE: nx = IDLE; endcase end
  assign now = (L+1)'(B) - (L+1)'(so > dd ? so : dd), w_done = w_v & w_r;
  logic arq; always_ff @(posedge clk or negedge rst_n) if (!rst_n) arq <= 0; else if (st == CALC) arq <= 1; else if (ar_v && ar_r) arq <= 0;
  assign ar_v = st == RD && arq, ar_a = {s1[39:L], {L{1'b0}}}, ar_len = 0, r_r = st == RD && !arq;
  logic awq; always_ff @(posedge clk or negedge rst_n) if (!rst_n) awq <= 0; else if (st == RD) awq <= 1; else if (aw_v && aw_r) awq <= 0;
  assign aw_v = st == WR && awq, aw_a = {d1[39:L], {L{1'b0}}}, w_v = st == WR && !awq;
  assign sh = {2{hold}} >> {so - dd, 3'b0}; assign w_d = sh[B*8-1:0];
  always_comb begin w_s = '0; for (int k = 0; k < B; k++) w_s[k] = k >= dd && k < 32'(dd) + (left < 16'(now) ? 32'(left) : 32'(now)); end
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin st <= IDLE; d <= '0; i1 <= 0; i2 <= 0; left <= 0; s0 <= 0; d0 <= 0; s1 <= 0; d1 <= 0; hold <= '0; irq <= 0; bytes <= 0; end
    else begin
      st <= nx; irq <= st == DONE && d.irq;
      if (st == FETCH) begin d <= q[rp[1:0]]; s0 <= q[rp[1:0]].src; d0 <= q[rp[1:0]].dst; s1 <= q[rp[1:0]].src; d1 <= q[rp[1:0]].dst; left <= q[rp[1:0]].len; i1 <= 0; i2 <= 0; end
      if (r_v && r_r) hold <= r_d;
      if (w_done) begin s1 <= s1 + now; d1 <= d1 + now; left <= left > 16'(now) ? left - 16'(now) : '0; bytes <= bytes + 32'($countones(w_s)); end
      if (st == NEXT) begin
        left <= d.len;
        if (i1 + 1 < d.n1) begin i1 <= i1 + 1; s0 <= s0 + d.ss1; d0 <= d0 + d.ds1; s1 <= s0 + d.ss1; d1 <= d0 + d.ds1; end
        else if (i2 + 1 < d.n2) begin i1 <= 0; i2 <= i2 + 1; s0 <= s0 + d.ss2; d0 <= d0 + d.ds2; s1 <= s0 + d.ss2; d1 <= d0 + d.ds2; end
      end
    end
endmodule
