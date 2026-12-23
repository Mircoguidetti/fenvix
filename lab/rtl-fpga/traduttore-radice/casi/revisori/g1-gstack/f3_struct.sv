module q(input logic clk, input logic we, input logic [3:0] x, output logic [8:0] o0);
  typedef struct packed { logic v; logic [3:0] a; logic [3:0] b; } t;
  t s;
  always_ff @(posedge clk) begin s.v <= we; if (we) s.a <= x; else s.b <= x; end
  assign o0 = s;
endmodule
