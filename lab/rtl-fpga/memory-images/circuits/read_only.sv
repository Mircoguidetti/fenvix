// about: a memory that nobody writes
// image: mem loadable
// second: small.hex small_b.hex
module read_only(input clk, input [2:0] a, output reg [7:0] q);
  reg [7:0] mem [0:7];
  initial $readmemh("small.hex", mem);
  always @(posedge clk) q <= mem[a];
endmodule
