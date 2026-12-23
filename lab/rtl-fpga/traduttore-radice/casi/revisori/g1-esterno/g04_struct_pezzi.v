module q(input clk, input we, input [3:0] a, output [7:0] o);
  typedef struct packed { logic [3:0] a; logic [3:0] b; } t; t s;
  always @(posedge clk) if (we) s.a <= 4'd6;
  always @(posedge clk) if (we) s.b <= a;
  assign o = s;
endmodule
