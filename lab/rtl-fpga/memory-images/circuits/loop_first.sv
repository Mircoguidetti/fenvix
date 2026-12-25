// about: a loop, then a short file on top
// image: mem fixed
// second: range.hex range_b.hex
module loop_first(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q);
  reg [7:0] mem [0:7]; integer i;
  initial begin for (i = 0; i < 8; i = i + 1) mem[i] = 8'hee; $readmemh("range.hex", mem); end
  always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end
endmodule
