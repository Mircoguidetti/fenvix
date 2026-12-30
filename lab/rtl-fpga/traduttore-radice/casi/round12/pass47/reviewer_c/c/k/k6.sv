// function with a wide struct state that walks
module k6 (input logic clk, we, input logic [3:0] wa, h, input logic [79:0] wd, output logic [79:0] q);
  typedef struct packed {logic [75:0] d; logic [3:0] nxt;} n_t; n_t m [16];
  always_ff @(posedge clk) if (we) m[wa] <= wd;
  function automatic n_t walk(input logic [3:0] a); n_t c; c = m[a]; for (int i = 0; i < 4; i++) begin if (c.nxt == 0) break; c = m[c.nxt]; end return c; endfunction
  assign q = walk(h);
endmodule
