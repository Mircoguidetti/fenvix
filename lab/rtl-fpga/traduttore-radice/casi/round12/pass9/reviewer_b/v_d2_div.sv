module t(input clk, input signed [31:0] a, b, output signed [31:0] q);
  assign q = a / b;
endmodule
