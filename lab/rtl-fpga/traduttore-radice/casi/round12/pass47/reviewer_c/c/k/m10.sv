module m10 (input logic clk, we, input logic [2:0] wa, h, input logic [99:0] wd, output logic [99:0] q);
  typedef struct packed {logic [96:0] d; logic [2:0] nxt;} n_t; n_t m [8]; task automatic put(input logic [2:0] a, input n_t v); m[a] = v; endtask always_ff @(posedge clk) begin if (we) put(wa, wd); else put(m[h].nxt, wd); q <= m[wa]; end
endmodule
