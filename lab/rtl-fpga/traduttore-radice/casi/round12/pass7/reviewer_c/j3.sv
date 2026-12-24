module j3(input clk, input [159:0] a, output o);
  logic x, y;
  always_comb begin x = a[0] ? y : a[1]; end
  always_comb begin y = a[0] ? a[2] : ~x; end
  assign o = x ^ y;
endmodule
