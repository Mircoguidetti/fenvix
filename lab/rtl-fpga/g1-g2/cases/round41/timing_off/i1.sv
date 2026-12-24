`include "i1_cells.svh"
package i1_pkg; localparam logic [7:0] V = 8'd8; task automatic settle(); #3; endtask endpackage
module i1(input logic clk, input logic [7:0] d, output logic [7:0] q);
  always @(posedge clk) q <= d + i1_pkg::V;
endmodule
