module q(input clk, input we, input [3:0] x, output [3:0] o0, output [3:0] o1);
  typedef struct packed { logic [1:0] a; logic [1:0] b; } t; t s; reg [3:0] z = 4'd0;
  always @(posedge clk) if (we) s <= 4'd6;
  always @(posedge clk) z <= x;
  assign o0 = s; assign o1 = z;
endmodule
