// about: an `if` on an input: which contents there are is not known before the run
// stop: which is not a register
module if_input(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q);
  reg [7:0] mem [0:7];
  initial if (we) $readmemh("small.hex", mem);
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end
endmodule
