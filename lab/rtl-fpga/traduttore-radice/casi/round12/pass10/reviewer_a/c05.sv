module c05(input clk, input s, output reg signed [63:0] t);
  always @(posedge clk) t <= 64'sh8000000000000000 / (s ? -64'sd1 : 64'sd2);
endmodule
