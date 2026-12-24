module b2(input clk, input rst, en, input [2:0] d, output [3:0] y, output [2:0] o);
  logic [2:0] w; logic [3:0] l4;
  assign w[0] = d[0]; assign w[1] = w[0] ^ d[1]; assign w[2] = w[1] ^ d[2];
  always_latch if (rst) l4 = 0; else if (en) l4 = {w[2],w};
  assign y = l4; assign o = w;
endmodule
