module q(input clk, input we, input [3:0] a, output [7:0] o, output reg [3:0] z);
  typedef union packed { logic [7:0] a; logic [1:0][3:0] b; } t;
  t s;
  always @(posedge clk) begin if (we) s.a <= 8'h63; z <= a; end
  assign o = s;
endmodule
