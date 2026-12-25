// about: $readmemb
// image: mem loadable
// second: bits.bin bits_b.bin
module binary(input clk, input we, input [3:0] a, input [12:0] d, output reg [12:0] q);
  reg [12:0] mem [0:15];
  initial $readmemb("bits.bin", mem);
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end
endmodule
