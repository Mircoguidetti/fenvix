// 2 clocks: core + mem at 2x, handshake toggles, pulse sync, gated by functional enable with derived regs clocks; reset of one domain made in the other
module d06 (input logic ck, ck2, prst_n, input logic req, input logic [15:0] d, output logic ack, output logic [31:0] q, output logic bz, input logic [1:0] m);
  logic t, t1, t2, t3, a, a1, a2, sft, sr1, sr2; logic [15:0] h; logic [31:0] ac; logic en_l; logic [3:0] idle; logic gck;
  always_ff @(posedge ck or negedge prst_n) if (!prst_n) begin t <= 0; {a1, a2} <= 0; ack <= 0; sft <= 0; end else begin {a2, a1} <= {a1, a}; ack <= a2 ^ a1; if (req && !bz) begin t <= ~t; h <= d; end sft <= m == 3; end
  assign bz = t ^ a2;
  wire rn = prst_n & ~sr2; always_ff @(posedge ck2 or negedge prst_n) if (!prst_n) {sr2, sr1} <= '1; else {sr2, sr1} <= {sr1, sft};
  always_ff @(posedge ck2 or negedge prst_n) if (!prst_n) begin {t3, t2, t1} <= 0; idle <= 0; end else begin {t3, t2, t1} <= {t2, t1, t}; idle <= (t3 ^ t2) ? 0 : idle + !(&idle); end
  always_latch if (!ck2) en_l = (t3 ^ t2) | ~rn | idle < 4;
  assign gck = ck2 & en_l;
  always_ff @(posedge gck or negedge rn) if (!rn) begin ac <= 0; a <= 0; end else begin if (t3 ^ t2) begin case (m) 0: ac <= ac + h; 1: ac <= {ac[15:0], h}; 2: ac[h[4:0] +: 8] <= h[15:8]; default: ac <= ~ac; endcase end a <= t2; end
  always_ff @(posedge ck) if (ack) q <= ac;
endmodule
