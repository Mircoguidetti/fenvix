module j2(input clk, input [159:0] a, output o);
  logic [160:0] c, d;
  always_comb for (int i = 0; i < 160; i++) c[i+1] = d[i] ^ a[i];
  always_comb begin d = c; d[0] = 1'b1; end
  assign o = d[160];
endmodule
