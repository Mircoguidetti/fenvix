module s6(input clk, input [63:0] a, input [5:0] sh, output logic [63:0] y);
  always_comb begin y = a; for (int i = 0; i < 64; i++) if (i < sh) y = {y[0], y[63:1]}; end
endmodule
