// about: two files in one memory
// image: mem fixed
// second: small.hex small_b.hex
module two_files(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q);
  reg [7:0] mem [0:7];
  initial begin $readmemh("small.hex", mem); $readmemh("range.hex", mem, 1); end
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end
endmodule
