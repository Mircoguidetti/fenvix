// clocks that rise together: clk, half and quarter clock made outside, gated copies; MAC in fast domain, coefficients in slow domain, handoff by phase counters, registers read across
module e03 (input logic ck1, ck2, ck4, rst_n, en, input logic [7:0] a, w, output logic [19:0] s, output logic [7:0] t2, output logic [15:0] t4);
  logic e1l, e2l, g1, g2; logic [7:0] w4, w2; logic [1:0] ph; logic [19:0] ac; logic run;
  always_ff @(posedge ck4 or negedge rst_n) if (!rst_n) begin w4 <= 0; run <= 0; t4 <= 0; end else begin w4 <= w; run <= en; t4 <= {t4[7:0], s[7:0]}; end
  always_latch if (!ck1) e1l = run; always_latch if (!ck2) e2l = run & w4[0];
  assign g1 = ck1 & e1l, g2 = ck2 & e2l;
  always_ff @(posedge g1 or negedge rst_n) if (!rst_n) begin ph <= 0; ac <= 0; end else begin ph <= ph + 1; ac <= (ph == 0 ? 20'd0 : ac) + 20'(a * w2); end
  always_ff @(posedge g2 or negedge rst_n) if (!rst_n) begin w2 <= 0; t2 <= 0; end else begin w2 <= w4 ^ ac[7:0]; t2 <= t2 + {6'b0, ph}; end
  always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) s <= 0; else if (ph == 0) s <= ac;
endmodule
