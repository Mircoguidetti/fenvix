module m7 (input logic clk, we, input logic [2:0] wa, h, input logic [99:0] wd, output logic [99:0] q);
  typedef struct packed {logic [96:0] d; logic [2:0] nxt;} n_t; n_t m [8]; n_t c; always_comb c = m[h]; always_ff @(posedge clk) begin if (we) m[wa] = wd; else m[c.nxt] = {wd[99:3], c.nxt}; q <= m[wa]; end
endmodule
