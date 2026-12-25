// about: 40 bits, with different digits in every word
// image: mem loadable
// second: w40.hex w40_b.hex
module wide(input clk, input we, input [3:0] a, input [39:0] d, output reg [39:0] q);
  reg [39:0] mem [0:15];
  initial $readmemh("w40.hex", mem);
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end
endmodule
