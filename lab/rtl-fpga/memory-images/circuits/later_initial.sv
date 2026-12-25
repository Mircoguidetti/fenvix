// about: the contents read in a later initial
// image: mem fixed
// second: small.hex small_b.hex
module later_initial(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q, output reg [7:0] first);
  reg [7:0] mem [0:7];
  initial $readmemh("small.hex", mem);
  initial first = mem[0] + mem[1];
  always @(posedge clk) begin if (we) begin mem[a] <= d; first <= first + 1; end q <= mem[a]; end
endmodule
