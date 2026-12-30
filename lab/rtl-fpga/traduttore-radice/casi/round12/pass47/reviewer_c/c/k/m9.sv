module m9 (input logic clk, we, input logic [2:0] wa, h, input logic [99:0] wd, output logic [99:0] q);
  typedef struct packed {logic [96:0] d; logic [2:0] nxt;} n_t; n_t m [8]; always_comb begin for (int i = 0; i < 8; i++) m[i] = wd ^ 100'(i); m[m[h].nxt] = ~wd; m[m[wa].nxt] = m[m[h].nxt]; end always_ff @(posedge clk) q <= m[wa];
endmodule
