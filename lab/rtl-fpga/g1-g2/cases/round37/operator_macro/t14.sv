`define PFX(n) cfg_``n
package t14_pkg;
  localparam int `PFX(A)_W = 3;
endpackage
module t14(input logic clk, input logic [7:0] d, output logic [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + t14_pkg::cfg_A_W;
endmodule
