module m6 (input logic clk, we, input logic [2:0] wa, h, input logic [99:0] wd, output logic [99:0] q);
  typedef struct packed {logic [96:0] d; logic [2:0] nxt;} n_t; n_t m [8]; logic [2:0] k [2]; assign k[0] = m[h].nxt; assign k[1] = k[0] ^ 3'd1; always_ff @(posedge clk) begin if (we) m[wa] = wd; else m[k[1]] = wd; q <= m[wa]; end
endmodule
