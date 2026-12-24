package i4_pkg; localparam logic [7:0] V = 8'd8;
`include "i4_defs.svh"
task automatic settle(); #3; endtask
endpackage
module i4(input logic clk, input logic [7:0] d, output logic [7:0] q);
  always @(posedge clk) q <= d + i4_pkg::V;
endmodule
