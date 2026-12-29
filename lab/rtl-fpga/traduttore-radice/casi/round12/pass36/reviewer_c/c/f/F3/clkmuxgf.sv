module t(input logic ca, cb, rst_n, s, input logic [7:0] d, output logic [7:0] q, output logic co); logic a1,a2,b1,b2;
 always_ff @(posedge ca or negedge rst_n) if (!rst_n) a1 <= 0; else a1 <= ~s & ~b2; always_ff @(negedge ca or negedge rst_n) if (!rst_n) a2 <= 0; else a2 <= a1;
 always_ff @(posedge cb or negedge rst_n) if (!rst_n) b1 <= 0; else b1 <= s & ~a2; always_ff @(negedge cb or negedge rst_n) if (!rst_n) b2 <= 0; else b2 <= b1;
 assign co = (ca & a2) | (cb & b2); always_ff @(posedge co or negedge rst_n) if (!rst_n) q <= 0; else q <= q + d; endmodule
