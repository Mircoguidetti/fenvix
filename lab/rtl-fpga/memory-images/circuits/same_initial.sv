// about: first = mem[0] after $readmemh in the same initial
// image: mem fixed
// second: small.hex small_b.hex
module same_initial(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q, output reg [7:0] first);
  reg [7:0] mem [0:7];
  initial begin $readmemh("small.hex", mem); first = mem[0]; end
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a] ^ first; end
endmodule
