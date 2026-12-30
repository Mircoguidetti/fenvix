module m12 (input logic clk, we, input logic [2:0] wa, h, input logic [99:0] wd, output logic [99:0] q);
  typedef struct packed {logic [96:0] d; logic [2:0] nxt;} n_t; n_t m [8]; logic [2:0] p [8]; always_comb for (int i = 0; i < 8; i++) p[i] = m[i].nxt; always_ff @(posedge clk) begin if (we) m[wa] = wd; else m[p[h]] = wd; q <= m[wa]; end
endmodule
