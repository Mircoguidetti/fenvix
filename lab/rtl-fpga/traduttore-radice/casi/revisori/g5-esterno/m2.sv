module q(input clk, input a, b, en, input [3:0] d, output y0, y1, y2, output [3:0] y4, output reg [3:0] y5, output y6, y7);
 and g1(y0, a, b); 
 nand g2(y1, a, b, en);
 assign #3 y2 = a;
 assign #1 y4 = d;
 always @(posedge clk) y5 <= #1 d;
 not (y6, a);
 xor (y7, a, b, en);
endmodule
