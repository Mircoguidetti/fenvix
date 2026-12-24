// 1-bit latch with a reset whose data goes through a variable-level loop
module b1(input clk, input rst, en, input [2:0] d, output y, output y4_, output [2:0] o);
  logic [2:0] w; logic l; logic [3:0] l4;
  assign w[0] = d[0]; assign w[1] = w[0] ^ d[1]; assign w[2] = w[1] ^ d[2];
  always_latch if (rst) l = 0; else if (en) l = w[2];
  assign y = l; assign o = w; assign y4_ = 0;
endmodule
