module k2 (input logic clk, we, st, input logic [3:0] wa, h, input logic [79:0] wd, output logic [79:0] q);
  typedef struct packed {logic [75:0] d; logic [3:0] nxt;} n_t; n_t m [16];
  always_ff @(posedge clk) begin automatic n_t c = m[h]; c = m[c.nxt]; if (st) q <= c; if (we) m[wa] <= wd; end
endmodule
