// about: two memories, one read only
// image: code loadable, data loadable
// second: small.hex small_b.hex
module two(input clk, input we, input [2:0] a, input [7:0] d, output reg [7:0] q, output reg [7:0] r);
  reg [7:0] code [0:7]; reg [7:0] data [0:7];
  initial begin $readmemh("small.hex", code); $readmemh("addr.hex", data); end
  always @(posedge clk) begin if (we) data[a] <= d; q <= code[data[a][2:0]]; r <= data[code[a][2:0]]; end
endmodule
