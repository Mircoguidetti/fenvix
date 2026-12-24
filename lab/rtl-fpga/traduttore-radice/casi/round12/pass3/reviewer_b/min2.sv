module min2(input clk, input rst, input [99:0] v, output reg [7:0] c);
  // counts one for every clock in which some bit is on: the last <= wins
  integer i;
  always @(posedge clk) if (rst) c <= 0; else for (i = 0; i < 100; i = i + 1) if (v[i]) c <= c + 1;
endmodule
