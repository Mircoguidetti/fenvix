//C c1=2@0,c2=4@1
module t(input c1, c2, en, input [3:0] d, output logic [3:0] q, r);
  logic l, m;
  always_latch if (!c1) l = en;
  always_latch if (!c2) m = l;
  always_ff @(posedge c1) if (l) q <= d;
  always_ff @(posedge c2) if (m) r <= q;
endmodule
