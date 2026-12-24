module k2(input clk, input en, input [2:0] d, output [3:0] o);
  logic [2:0] w; logic [1:0] y [0:1];
  assign w[2] = w[1] ^ d[2]; assign w[1] = w[0] ^ d[1]; assign w[0] = d[0];
  always @* if (en) y[1] = y[1] | w[2:1];
  always @* y[0] = d[1:0];
  assign o = {y[1],y[0]};
endmodule
