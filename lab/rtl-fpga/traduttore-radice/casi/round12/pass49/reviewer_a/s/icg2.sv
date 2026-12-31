//C c1=2@0,c2=4@1
module t(input c1, c2, sel, en, input [3:0] d, output logic [3:0] q, r);
  wire clk = sel ? c1 : c2; logic l;
  always_latch if (!clk) l = en;
  wire gc = clk & l;
  always_ff @(posedge gc) q <= d;
  always_ff @(posedge c2) r <= q;
endmodule
