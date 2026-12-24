// round 28 (external, HIGH: import at file level; genera.py must stop)
// a chip with its package, imported at file level (compilation unit)
package ipkg; localparam logic [7:0] K = 8'd1; endpackage
import ipkg::*;
module ip(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + K;
endmodule
