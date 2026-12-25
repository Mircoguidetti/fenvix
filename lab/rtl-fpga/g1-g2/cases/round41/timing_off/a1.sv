/* verilator lint_save */
/* verilator lint_off WIDTH */
/* verilator timing_off */
package a1_cells; localparam int N = 1; task automatic w(); #1; endtask endpackage
/* verilator lint_restore */
package a1_pkg;
  localparam logic [7:0] V = 8'd8;
  task automatic settle(); #3; endtask
endpackage
module a1(input logic clk, input logic [7:0] d, output logic [7:0] q);
  always @(posedge clk) q <= d + a1_pkg::V;
endmodule
