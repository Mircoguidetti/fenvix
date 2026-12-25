module z04(input clk, input [95:0] c, input [1:0] i, input [7:0] d, output reg [95:0] r);
  always_comb begin r = c; r[((2 - i) * 1 + 4) -: 8] = d; end
endmodule
