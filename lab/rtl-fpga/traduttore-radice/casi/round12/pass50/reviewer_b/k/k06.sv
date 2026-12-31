module k06(input logic a, b, input logic [3:0] d, input logic e, output logic [3:0] x, y);
  logic l; always_latch if (~a & ~b) l = e; wire g = l & (a | b); always_ff @(posedge g) x <= d; always_ff @(posedge a, posedge b) y <= x + {3'b0, a} + {2'b0, b, 1'b0};
endmodule
