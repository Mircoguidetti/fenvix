// array latch that accumulates a value coming from a variable-level loop
module k1(input clk, input en, input i, input [2:0] d, output [2:0] o, output [2:0] p);
  logic [2:0] w; logic [1:0] y [0:1];
  assign w[2] = w[1] ^ d[2]; assign w[1] = w[0] ^ d[1]; assign w[0] = d[0];
  always @* if (en) y[i] = y[i] | w[2:1];
  assign o = y[0]; assign p = {1'b0,y[1]};
endmodule
