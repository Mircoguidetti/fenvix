module t(input [7:0] d, output [7:0] q);
  wire [9:0] init = 10'h2a5;
  assign q = init[15:8] ^ d;
endmodule
