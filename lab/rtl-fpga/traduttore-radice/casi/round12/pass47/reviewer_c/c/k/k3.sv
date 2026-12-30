// the same with the pointer in the highest bits
module k3 (input logic clk, we, st, input logic [3:0] wa, h, input logic [79:0] wd, output logic [79:0] q);
  typedef struct packed {logic [3:0] nxt; logic [75:0] d;} n_t; n_t m [16]; n_t c;
  always_ff @(posedge clk) begin if (we) m[wa] <= wd; if (st) q <= c; end
  always_comb begin c = m[h]; c = m[c.nxt]; c.d ^= 76'(m[c.nxt]); end
endmodule
