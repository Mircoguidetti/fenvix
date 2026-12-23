module colon_plus(input clk, input s, input signed [3:0] a, input signed [2:0] b, output reg signed [15:0] q);
  always @(posedge clk) q <= (s?a:+(b))+(s?b:+a)*(a<b);
endmodule
