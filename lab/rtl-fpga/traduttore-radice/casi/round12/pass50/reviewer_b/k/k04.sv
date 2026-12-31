module k04(input logic a, b, input logic [3:0] d, output logic [3:0] x, y, z);
  logic h; always_ff @(posedge a) h <= ~h; logic h4; always_ff @(posedge h) h4 <= ~h4; always_ff @(posedge b) x <= d + {h, h4, 2'b0}; always_ff @(posedge h4 or posedge b) if (b) y <= 0; else y <= x; always_latch if (h & ~b) z = y + d;
endmodule
