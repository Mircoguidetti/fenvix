// about: a memory that nobody writes, read at a constant address
// image: mem any
// second: small.hex small_b.hex
module constant_address(input clk, input [7:0] d, output reg [7:0] q);
  reg [7:0] mem [0:7];
  initial $readmemh("small.hex", mem);
  always @(posedge clk) q <= mem[1] ^ d;
endmodule
