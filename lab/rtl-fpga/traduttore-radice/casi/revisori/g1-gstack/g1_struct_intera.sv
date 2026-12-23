module q(input logic clk, input logic we, input logic [3:0] x, output logic [3:0] o0, output logic o1);
  typedef struct packed { logic v; logic [3:0] a; logic [3:0] b; } t;
  t s;
  always_ff @(posedge clk) s <= '{v: we, a: x, b: s.a};
  assign o0 = s.b; assign o1 = s.v;
endmodule
