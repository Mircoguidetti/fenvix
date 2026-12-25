// about: a memory that is read and written
// image: mem loadable
// second: small.hex small_b.hex
module written(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q);
  reg [7:0] mem [0:7];
  initial $readmemh("small.hex", mem);
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end
endmodule
