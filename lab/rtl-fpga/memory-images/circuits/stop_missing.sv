// about: the file is missing: Verilator goes on with zeros, we stop
// stop: not_there.hex
module stop_missing(input clk, input [1:0] a, output reg [7:0] q);
  reg [7:0] mem [0:3];
  initial $readmemh("not_there.hex", mem);
  always @(posedge clk) q <= mem[a];
endmodule
