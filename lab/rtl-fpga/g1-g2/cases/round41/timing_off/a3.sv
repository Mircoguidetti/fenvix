/* verilator timing_off */
/* verilator lint_save */
/* verilator timing_on */
package a3_x; localparam int N = 1; endpackage
/* verilator lint_restore */
package a3_pkg;
  localparam logic [7:0] V = 8'd8;
  task automatic settle(); #3; endtask
endpackage
/* verilator timing_on */
module a3(input logic clk, input logic [7:0] d, output logic [7:0] q);
  always @(posedge clk) q <= d + a3_pkg::V;
endmodule
