module c02(input clk, input s, output signed [31:0] t);
  assign t = 32'sh80000000 / (s ? -32'sd1 : 32'sd2);
endmodule
