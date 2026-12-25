// about: with a range, also backwards, and with an array that starts from 4
// image: up loadable, down loadable, from loadable
// second: range.hex range_b.hex
module with_range(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q, output reg [7:0] r, output reg [7:0] s);
  reg [7:0] up [0:7]; reg [7:0] down [0:7]; reg [7:0] from [4:11];
  initial begin $readmemh("range.hex", up, 2, 4); $readmemh("range.hex", down, 6, 4); $readmemh("range.hex", from, 9); end
  always @(posedge clk) begin if (we) begin up[a] <= d; down[a] <= d; from[4 + a] <= d; end q <= up[a]; r <= down[a]; s <= from[4 + a]; end
endmodule
