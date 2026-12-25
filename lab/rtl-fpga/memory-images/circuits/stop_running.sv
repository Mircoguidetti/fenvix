// about: a file read while the circuit runs
// stop: outside of an `initial`
module stop_running(input clk, input load, input [2:0] a, output reg [7:0] q);
  reg [7:0] mem [0:7];
  always @(posedge clk) begin if (load) $readmemh("small.hex", mem); q <= mem[a]; end
endmodule
