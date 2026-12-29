module t(input ca, cb, sel, rst_n, input [3:0] d, output logic [3:0] q, output o);
 logic s0a, s0b, s1a, s1b; always_ff @(posedge ca or negedge rst_n) if (!rst_n) s0a <= 0; else s0a <= ~sel & ~s1b; always_ff @(negedge ca or negedge rst_n) if (!rst_n) s0b <= 0; else s0b <= s0a;
 always_ff @(posedge cb or negedge rst_n) if (!rst_n) s1a <= 0; else s1a <= sel & ~s0b; always_ff @(negedge cb or negedge rst_n) if (!rst_n) s1b <= 0; else s1b <= s1a;
 assign o = (ca & s0b) | (cb & s1b); always_ff @(posedge o or negedge rst_n) if (!rst_n) q <= 0; else q <= q + d; endmodule
