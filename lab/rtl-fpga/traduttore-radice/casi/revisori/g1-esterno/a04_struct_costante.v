module q(input clk, input we, output [7:0] o);
  typedef struct packed { logic [3:0] a; logic [3:0] b; } t;
  t s;
  always @(posedge clk) if (we) s <= 8'h63;
  assign o = s;
endmodule
