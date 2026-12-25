// about: the name of the file comes from the command line
// stop: VALUEPLUSARGS
module stop_name(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q);
  reg [7:0] mem [0:7]; reg [8*16-1:0] name;
  initial begin if ($value$plusargs("mem=%s", name)) $readmemh(name, mem); end
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end
endmodule
