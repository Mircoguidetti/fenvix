module q(input clk, input we, input [3:0] a, output [7:0] o, output reg [3:0] z);
  typedef struct packed { logic [3:0] a; logic [3:0] b; } t;
  t s;
  always_ff @(posedge clk) begin if (we) begin s.a <= 4'd6; s.b <= a; end z <= a; end
  assign o = s;
endmodule
