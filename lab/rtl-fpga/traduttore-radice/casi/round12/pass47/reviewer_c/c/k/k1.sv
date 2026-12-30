// walk of a linked list with a local copy of a wide node
module k1 (input logic clk, we, input logic [3:0] wa, h, input logic [79:0] wd, output logic [79:0] q);
  typedef struct packed {logic [75:0] d; logic [3:0] nxt;} n_t; n_t m [16]; n_t c;
  always_ff @(posedge clk) if (we) m[wa] <= wd;
  always_comb begin c = m[h]; for (int i = 0; i < 3; i++) if (c.d[0]) c = m[c.nxt]; q = c; end
endmodule
