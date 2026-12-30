// clock divider, glitch free clock mux, scan chain, reset sync, test logic, multi domain counters
module c11 (input logic ck, tck, arst_n, scan_en, si, tm, sel, input logic [7:0] d, output logic so, output logic [7:0] q0, q1, q2, output logic co);
  logic [2:0] dv; logic s1, s1b, s2, s2b; logic [1:0] rs;
  wire rst_n = tm ? arst_n : rs[1];
  always_ff @(posedge ck or negedge arst_n) if (!arst_n) rs <= 0; else rs <= {rs[0], 1'b1};
  always_ff @(posedge ck or negedge rst_n) if (!rst_n) dv <= 0; else dv <= dv + 3'd1;
  always_ff @(negedge ck or negedge rst_n) if (!rst_n) s1 <= 0; else s1 <= sel & ~s2;
  always_ff @(negedge tck or negedge rst_n) if (!rst_n) s2 <= 0; else s2 <= ~sel & ~s1;
  wire gck = (ck & s1) | (tck & s2); wire dck = tm ? ck : dv[1];
  always_ff @(posedge gck or negedge rst_n) if (!rst_n) q0 <= 0; else q0 <= scan_en ? {q0[6:0], si} : q0 + d;
  always_ff @(posedge dck or negedge rst_n) if (!rst_n) q1 <= 0; else if (scan_en) q1 <= {q1[6:0], q0[7]}; else q1 <= q1 ^ d;
  logic l; always_latch if (!dck) l <= d[0] | tm; wire g2 = dck & l;
  always_ff @(posedge g2) q2 <= q1 - q2;
  assign so = q1[7], co = gck;
endmodule
