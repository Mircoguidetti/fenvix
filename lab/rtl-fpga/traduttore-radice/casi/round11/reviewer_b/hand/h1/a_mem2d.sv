//C clk=2
module a_mem2d(input clk, input we, input [1:0] x, input [2:0] y, input [1:0] rx, input [2:0] ry, input [15:0] d, input [1:0] be, output [15:0] q);
 reg [15:0] m [0:2][0:5]; integer k; always @(posedge clk) for (k = 0; k < 2; k = k + 1) if (we & be[k]) m[x][y][8*k +: 8] <= d[8*k +: 8]; assign q = m[rx][ry];
endmodule
