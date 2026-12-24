// round 29 (external, MEDIUM: a bench that imports the chip package)
package cfg_pkg;
  localparam logic [7:0] K = 8'd1;
endpackage
module pk(input clk, input [7:0] d, output reg [7:0] q);
  import cfg_pkg::*;
  initial q = 8'h00;
  always @(posedge clk) q <= d + K;
endmodule
