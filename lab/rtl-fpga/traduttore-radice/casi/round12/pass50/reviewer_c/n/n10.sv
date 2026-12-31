module n10 (input clk, input [1:0] s, input [3:0] d, output reg q); supply0 vss; tri b; wire [1:0] n;
  bufif1 b0 (b, d[0], s[0]); bufif1 b1 (b, d[1], s[1]); assign b = (s == 0) ? vss : 1'bz;
  always @(posedge clk) q <= b;
endmodule
