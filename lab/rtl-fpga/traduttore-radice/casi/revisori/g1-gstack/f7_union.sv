module q(input logic clk, input logic we, input logic [7:0] x, output logic [7:0] o0);
  typedef union packed { logic [7:0] a; struct packed { logic [3:0] h; logic [3:0] l; } b; } t;
  t s;
  always_ff @(posedge clk) if (we) s.a <= x; else s.b.h <= x[3:0];
  assign o0 = s;
endmodule
