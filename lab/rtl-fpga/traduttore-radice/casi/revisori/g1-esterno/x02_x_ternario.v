module q(input clk, input [2:0] s, input [3:0] a, b, output reg [3:0] o, output [3:0] p);
  always @(posedge clk) o <= s[0] ? a : s[1] ? b : 4'bxxxx;
  assign p = s[2] ? a + b : 4'bxxxx;
endmodule
