module q(input clk, input we, input [7:0] a, output [7:0] o);
  typedef struct packed { logic [3:0] a; logic [3:0] b; } t;
  t s = 8'h63;
  always @(posedge clk) if (we) s <= a;
  assign o = s;
endmodule
