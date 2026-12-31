// two gated clocks of two sources, or-ed; latch opened by both; data crossing
module k01(input logic a, b, ea, eb, input logic [3:0] d, output logic [3:0] p, q, r, output logic t);
  logic la, lb; always_latch if (!a) la = ea; always_latch if (!b) lb = eb; wire ga = a & la, gb = b & lb, gx = ga | gb;
  always_ff @(posedge ga) p <= d; always_ff @(posedge gb) q <= p ^ d; always_ff @(posedge gx) r <= q + p; always_ff @(negedge gx) t <= ^r;
endmodule
