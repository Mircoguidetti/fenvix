// about: a memory with two dimensions
// stop: dimension
module stop_matrix(input clk, input [1:0] a, input [1:0] b, output reg [7:0] q);
  reg [7:0] mem [0:1][0:3];
  initial $readmemh("small.hex", mem);
  always @(posedge clk) q <= mem[a[0]][b];
endmodule
