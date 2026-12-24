module k3(input clk, input en, input [2:0] d, output [3:0] o);
  logic [2:0] w; logic [3:0] y;
  assign w[2] = w[1] ^ d[2]; assign w[1] = w[0] ^ d[1]; assign w[0] = d[0];
  always @* if (en) y[w[2:1]] = 1'b1;
  assign o = y;
endmodule
