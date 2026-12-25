`ifndef VER
`define VER ({"a","b"})
`endif
module s3(input wire clk, input wire [7:0] d, output reg [7:0] q);
  wire [63:0] w = `VER;
  initial q = 0;
  always @(posedge clk) q <= d + w[23:16];
endmodule
