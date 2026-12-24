module m1(input clk, input en, input [3:0] a, output [3:0] o, output [3:0] p);
  logic [3:0] y;
  always_latch begin : b logic [3:0] t; t = y; if (en) y = a; end
  assign o = b.t; assign p = y;
endmodule
