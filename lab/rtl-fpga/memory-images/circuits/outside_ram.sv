// about: written, no contents, filled from outside by name
// loadable: mem
// image: mem loadable
// second: - word_k.hex
module outside_ram(input clk, input we, input [9:0] a, input [31:0] d, output reg [31:0] q, output [31:0] p);
  reg [31:0] mem [0:1023]; reg [9:0] pc = 3;
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; pc <= pc + 1; end
  assign p = mem[pc];
endmodule
