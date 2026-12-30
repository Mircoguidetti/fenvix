module m2 (input logic clk, we, input logic [2:0] wa, h, input logic [99:0] wd, output logic [99:0] q);
  typedef struct packed {logic [96:0] d; logic [2:0] nxt;} n_t; n_t m [8]; always_ff @(posedge clk) begin if (we) m[wa] = wd; else m[m[h].nxt][98:1] = wd[97:0]; q <= m[wa]; end
endmodule
