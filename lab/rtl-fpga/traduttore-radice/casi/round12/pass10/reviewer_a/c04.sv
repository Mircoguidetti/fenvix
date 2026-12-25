module c04(input clk, input s, output reg signed [31:0] t);
  always @(posedge clk) if (s) t <= 32'sh80000000 / (s ? -32'sd1 : 32'sd2); else t <= 5;
endmodule
