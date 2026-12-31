module k02(input logic a, b, rn, input logic [3:0] d, output logic [3:0] x, y, z, w);
  logic [3:0] l1, l2; always_latch if (a) l1 = d; always_latch if (!b) l2 = l1 + x; always_ff @(posedge a or negedge rn) if (!rn) x <= 0; else x <= l2; always_ff @(posedge b or negedge rn) if (!rn) y <= 0; else y <= l1 ^ x;
  always_ff @(negedge a) z <= y; always_ff @(negedge b) w <= z + l2;
endmodule
