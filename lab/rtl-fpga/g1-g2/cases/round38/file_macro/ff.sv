`define MY_FILE `__FILE__
package ff_pkg;
  localparam string F = `MY_FILE;
endpackage
module ff(input logic clk, input logic [7:0] d, output logic [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + 8'd1;
endmodule
