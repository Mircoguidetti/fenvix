module q(input clk, input we, input [7:0] a, output [7:0] o);
  typedef struct packed { logic [3:0] a; logic [3:0] b; } t; t s, n;
  always_comb begin n = s; if (we) n.a = a[3:0]; if (a[4]) n.b = a[7:4]; end
  always_ff @(posedge clk) s <= n;
  assign o = {s.b, s.a};
endmodule
