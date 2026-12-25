// about: more than 65,536 bits, never written
// image: mem loadable
// second: word.hex word_b.hex
module big_rom(input clk, input [11:0] a, output reg [31:0] q);
  reg [31:0] mem [0:4095];
  initial $readmemh("word.hex", mem);
  always @(posedge clk) q <= mem[a];
endmodule
