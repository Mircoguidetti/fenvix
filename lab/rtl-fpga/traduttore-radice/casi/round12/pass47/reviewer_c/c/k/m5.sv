module m5 (input logic clk, we, input logic [2:0] wa, h, input logic [99:0] wd, output logic [99:0] q);
  typedef struct packed {logic [96:0] d; logic [2:0] nxt;} n_t; n_t m [8]; function automatic logic [2:0] f(input logic [2:0] a); return m[a].nxt; endfunction always_ff @(posedge clk) begin if (we) m[wa] = wd; else m[f(h)] = wd; q <= m[wa]; end
endmodule
