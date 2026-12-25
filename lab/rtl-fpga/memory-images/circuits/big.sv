// about: more than 65,536 bits, written
// image: mem loadable
// second: word.hex word_b.hex
module big(input clk, input we, input [11:0] a, input [31:0] d, output reg [31:0] q, output [31:0] p);
  reg [31:0] mem [0:4095]; reg [11:0] pc = 12'd7;
  initial $readmemh("word.hex", mem);
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; pc <= pc + 12'd5; end
  assign p = mem[pc];
endmodule
