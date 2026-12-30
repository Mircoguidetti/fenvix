module m3 (input logic clk, we, input logic [2:0] wa, h, input logic [99:0] wd, output logic [99:0] q);
  typedef struct packed {logic [96:0] d; logic [2:0] nxt;} n_t; n_t m [2][4]; always_ff @(posedge clk) begin if (we) m[wa[2]][wa[1:0]] = wd; else m[m[h[2]][h[1:0]].nxt[2]][h[1:0]] = wd; q <= m[wa[2]][wa[1:0]]; end
endmodule
