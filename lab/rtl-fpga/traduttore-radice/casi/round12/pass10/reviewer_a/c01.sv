module c01(input clk, input s, output reg signed [31:0] t);
  always @(posedge clk) t <= 32'sh80000000 / (s ? -32'sd1 : 32'sd2);
endmodule
