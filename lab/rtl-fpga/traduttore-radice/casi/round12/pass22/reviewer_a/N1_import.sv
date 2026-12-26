package common_pkg; localparam int WIDTH = 8;  localparam int DEPTH = 4; endpackage
package wide_pkg;   localparam int WIDTH = 16; endpackage
module t import common_pkg::*, wide_pkg::WIDTH; (input clk, input [15:0] d, output logic [15:0] q);
  logic [WIDTH-1:0] r;          // wide_pkg::WIDTH: 16 bits
  always_ff @(posedge clk) r <= d;
  assign q = r;
endmodule
