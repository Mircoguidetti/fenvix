primitive mx(o, a, b, s); output o; input a, b, s; table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; 0 0 x : 0; 1 1 x : 1; endtable endprimitive
module c22(input [3:0] a, b, input s, input clk, output [3:0] y, output n, output reg [3:0] q); mx u[3:0](y, a, b, s); nand #1 (n, y[0], y[1], s); specify (a => y) = 1; endspecify always @(posedge clk) q = y; endmodule
