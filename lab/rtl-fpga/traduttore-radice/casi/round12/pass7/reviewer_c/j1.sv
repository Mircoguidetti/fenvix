module j1(input clk, input [159:0] a, output o);
  wire [160:0] c;
  for (genvar i = 159; i >= 0; i--) begin : g assign c[i+1] = c[i] ^ a[i]; end
  assign c[0] = 1'b1;
  assign o = c[160];
endmodule
