module l5(input clk, input a, b, input [3:0] d, output logic [3:0] y, output logic [3:0] o);
  logic [3:0] w; integer i;
  always_comb begin if (a) for (i = 0; i < 4; i = i + 1) y[i] = w[i] ^ d[i]; else y = d; end
  assign w = {y[2:0], b};
  assign o = i[3:0];
endmodule
