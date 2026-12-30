// glitch free clock multiplexer with an asynchronous reset: the last register has a clock made of two inputs, and the reset
module F3_clockmux(input logic ck, ck2, rst_n, sel, input logic [3:0] d, output logic [7:0] n); logic a1, a2, b1, b2; wire cks = a2 & ck | b2 & ck2;
  always_ff @(posedge ck or negedge rst_n) if (!rst_n) a1 <= 0; else a1 <= ~sel & ~b2;
  always_ff @(negedge ck or negedge rst_n) if (!rst_n) a2 <= 0; else a2 <= a1;
  always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) b1 <= 0; else b1 <= sel & ~a2;
  always_ff @(negedge ck2 or negedge rst_n) if (!rst_n) b2 <= 0; else b2 <= b1;
  always_ff @(posedge cks or negedge rst_n) if (!rst_n) n <= 0; else n <= n + d;
endmodule
