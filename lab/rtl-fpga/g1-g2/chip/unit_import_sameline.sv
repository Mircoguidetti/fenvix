// round 29 (gstack, HIGH: a declaration after a directive on the same line; genera.py must stop)
// a package imported at file level, on the same line as a `timescale directive
package ipkg; localparam logic [7:0] K = 8'd1; endpackage
`default_nettype wire import ipkg::*;
module ip(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + K;
endmodule
