// about: a digit x: Verilator chooses a value, we stop
// stop: unknown.hex
module stop_unknown(input clk, input [1:0] a, output reg [7:0] q);
  reg [7:0] mem [0:3];
  initial $readmemh("unknown.hex", mem);
  always @(posedge clk) q <= mem[a];
endmodule
