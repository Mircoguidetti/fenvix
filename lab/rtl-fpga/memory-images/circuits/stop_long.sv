// about: an address out of the memory: Verilator stops too
// stop: small.hex
module stop_long(input clk, input [1:0] a, output reg [7:0] q);
  reg [7:0] mem [0:3];
  initial $readmemh("small.hex", mem);
  always @(posedge clk) q <= mem[a];
endmodule
