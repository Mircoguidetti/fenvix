// local array of wide nodes, written at a place read from itself
module k4 (input logic clk, we, input logic [2:0] wa, h, input logic [79:0] wd, output logic [79:0] q);
  typedef struct packed {logic [75:0] d; logic [3:0] nxt;} n_t; n_t m [16];
  always_ff @(posedge clk) begin n_t t [16]; t = m; if (we) t[wa] = wd; else t[t[h].nxt] = wd; m <= t; q <= t[wa]; end
endmodule
