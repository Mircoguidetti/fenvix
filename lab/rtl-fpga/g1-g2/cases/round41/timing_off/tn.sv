// timing_off with a package that has no delays: nothing to follow
// verilator timing_off
package tn_pkg; localparam logic [7:0] V = 8'd8; endpackage
module tn(input logic clk, input logic [7:0] d, output logic [7:0] q);
  always @(posedge clk) q <= d + tn_pkg::V;
endmodule
