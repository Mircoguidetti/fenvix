//C clk=2
module drv(input en, input [7:0] d, inout [7:0] b); assign b = en ? d : 8'bz; endmodule
module tri_bus(input clk, input [1:0] s, input [7:0] a, c, output reg [7:0] q, output [7:0] y);
  tri [7:0] b; drv u0(s == 0, a, b); drv u1(s == 1, c, b); drv u2(s[1], a ^ c, b); assign y = b; always @(posedge clk) q <= b;
endmodule
