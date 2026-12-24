// a register file of 6 elements, reset together, read at column / 80
module div_crash6(input clk, input rst, input we, input [2:0] wa, input [7:0] d, input [9:0] x, output reg [7:0] q);
  reg [7:0] pal [0:5]; integer i;
  always @(posedge clk) if (rst) for (i = 0; i < 6; i = i + 1) pal[i] <= i; else if (we) pal[wa] <= d;
  always @(posedge clk) q <= pal[x / 80];
endmodule
