module z1 (input clk, input [1:0] s, input [3:0] d, output reg [3:0] q); supply0 vss; tri [3:0] b;
  assign b = s[0] ? {4{vss}} : s[1] ? d : 4'bzzzz; always @(posedge clk) q <= b;
endmodule
