module k5(input clk, input en, input rst, input [2:0] d, output [3:0] o);
  logic [2:0] w; logic [3:0] y;
  assign w[2] = w[1] ^ d[2]; assign w[1] = w[0] ^ d[1]; assign w[0] = d[0];
  always_latch if (rst) y = 0; else if (en) for (int i=0;i<4;i++) if (w[2:1]==i) y[i] = 1;
  assign o = y;
endmodule
