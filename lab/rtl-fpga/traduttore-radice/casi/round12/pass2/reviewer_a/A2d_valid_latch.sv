module A2d_valid_latch(input clk, input en, input vld, input [7:0] d, input [3:0] op, output logic [12:0] y, output logic [12:0] z);
  typedef struct packed { logic valid; logic [3:0] op; logic [7:0] data; } pkt_t; pkt_t p;
  always_latch if (en) p.valid = vld;                     // il bit di valido e' un latch
  always_comb begin p.op = op; p.data = d; y = p ^ 13'h55; end
  assign z = p;
endmodule
