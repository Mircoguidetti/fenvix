module k4(input clk, input en, input rst, input [2:0] d, output [3:0] o);
  logic [2:0] w; logic y [0:3];
  assign w[2] = w[1] ^ d[2]; assign w[1] = w[0] ^ d[1]; assign w[0] = d[0];
  always @* if (en) y[w[2:1]] = d[0];
  assign o = {y[3],y[2],y[1],y[0]};
endmodule
